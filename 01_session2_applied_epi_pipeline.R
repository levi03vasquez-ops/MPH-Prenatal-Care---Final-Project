# ==============================================================================
# 01_session2_applied_epi_pipeline.R
# Session 2: Beginner RStudio -> Multivariable Regression, OR vs PR & Intro GIS
# Project: Does Health Coverage Translate Into Earlier Prenatal Care? (Portland)
# ==============================================================================

# --- STEP 0: Install required packages ONCE if missing (uncomment if needed) ---
# install.packages(c("tidyverse", "broom", "sandwich", "lmtest", "sf", "tidycensus"))

library(tidyverse)
library(broom)
library(sandwich)
library(lmtest)

# --- STEP 1: Import & Missingness Audit (Always inspect before modeling!) -----
raw_df <- read_csv("data/synthetic_prams_ohp_multnomah.csv", show_col_types = FALSE)

# Confirm firewall flag
stopifnot(all(raw_df$SYNTHETIC_TRAINING_ONLY == TRUE))

# Audit unknown (99) vs NA vs No Care (88) on first_visit_month
raw_df |>
  mutate(timing_status = case_when(
    is.na(first_visit_month)     ~ "Missing (NA)",
    first_visit_month == 99      ~ "Unknown (99)",
    first_visit_month == 88      ~ "No Prenatal Care (88)",
    first_visit_month <= 3       ~ "First Trimester (1-3)",
    first_visit_month >= 4       ~ "Late Care (4-8)"
  )) |>
  count(timing_status, early_preg_insured) |>
  group_by(early_preg_insured) |>
  mutate(pct = round(100 * n / sum(n), 1))

# --- STEP 2: Clean & Operationalize Primary Binary Outcome --------------------
# Rule from GLOSSARY.md: 1 = Months 1-3; 0 = Months 4+ or No Care (88);
# Unknown (99) & NA -> NA (excluded from primary binary model, audited above!)
clean_df <- raw_df |>
  mutate(
    first_trimester_pnc = case_when(
      first_visit_month %in% 1:3      ~ 1L,
      first_visit_month %in% c(4:9, 88) ~ 0L,
      TRUE                            ~ NA_integer_
    ),
    race_ethnicity = fct_relevel(factor(race_ethnicity), "NH_White"),
    early_ins_label = factor(early_preg_insured, levels = c(0, 1),
                             labels = c("Uninsured Early", "Insured Early")),
    barrier_label = factor(lang_transit_barrier, levels = c(0, 1),
                           labels = c("No Severe Barrier", "Severe Lang/Transit Barrier"))
  )

# Primary complete-outcome analytic sample
analytic_df <- clean_df |> filter(!is.na(first_trimester_pnc))
cat("Analytic sample N =", nrow(analytic_df),
    "| Excluded unknown/missing =", nrow(clean_df) - nrow(analytic_df), "\n")

# --- STEP 3: Descriptive Statistics & Temporal Trap Demonstration -------------
# A. Early-pregnancy exposure vs. 1st-trimester initiation
analytic_df |>
  group_by(early_ins_label) |>
  summarise(
    n = n(),
    pct_1st_tri = round(100 * mean(first_trimester_pnc), 1),
    .groups = "drop"
  )

# B. Demonstrate why delivery_payer_bc misclassifies early-pregnancy exposure!
analytic_df |>
  count(early_ins_label, delivery_payer_bc) |>
  group_by(early_ins_label) |>
  mutate(pct = round(100 * n / sum(n), 1))

# C. Publication-grade ggplot2 chart: Stratified by Insurance & Barrier
plot_df <- analytic_df |>
  group_by(barrier_label, early_ins_label) |>
  summarise(
    n = n(),
    prop = mean(first_trimester_pnc),
    se = sqrt(prop * (1 - prop) / n),
    lwr = pmax(0, prop - 1.96 * se),
    upr = pmin(1, prop + 1.96 * se),
    .groups = "drop"
  )

p_strat <- ggplot(plot_df, aes(x = barrier_label, y = prop * 100, fill = early_ins_label)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.65) +
  geom_errorbar(aes(ymin = lwr * 100, ymax = upr * 100),
                position = position_dodge(width = 0.72), width = 0.18) +
  scale_fill_manual(values = c("#B34830", "#144536")) +
  labs(
    title = "SYNTHETIC TRAINING DATA: First-Trimester Initiation by Coverage & Barrier",
    subtitle = "Demonstrating effect modification: coverage gains shrink under severe language/transit barriers",
    x = NULL, y = "First-Trimester Initiation (%)", fill = "Early-Pregnancy Status",
    caption = "Source: Synthetic training file ONLY — do NOT cite as Portland/Oregon empirical results."
  ) +
  theme_minimal(base_size = 12) +
  ylim(0, 100)

print(p_strat)

# --- STEP 4: Multivariable Logistic Regression & DAG Discipline ---------------
# Model 1: Crude Logistic Regression
m_crude <- glm(first_trimester_pnc ~ early_preg_insured,
               data = analytic_df, family = binomial())

# Model 2: Total-Effect Adjusted Model (Adjust ONLY for confounders from DAG!)
m_total <- glm(first_trimester_pnc ~ early_preg_insured + maternal_age +
                 foreign_born + low_income_fpl + edu_hs_or_less + race_ethnicity,
               data = analytic_df, family = binomial())

# Model 3: Over-Adjusted Mediator Trap (WRONG for total effect — adds clinic_wait_barrier!)
m_mediator_trap <- update(m_total, . ~ . + clinic_wait_barrier)

# Compare Adjusted OR for early_preg_insured across models
bind_rows(
  tidy(m_crude, conf.int = TRUE, exponentiate = TRUE) |> mutate(model = "1. Crude Logistic"),
  tidy(m_total, conf.int = TRUE, exponentiate = TRUE) |> mutate(model = "2. DAG-Adjusted Total Effect"),
  tidy(m_mediator_trap, conf.int = TRUE, exponentiate = TRUE) |> mutate(model = "3. Over-Adjusted (Mediator Added)")
) |>
  filter(term == "early_preg_insured") |>
  select(model, OR = estimate, conf.low, conf.high, p.value)

# --- STEP 5: Why OR Overstates PR + Adjusted Predicted Probabilities ----------
# Modified Poisson Regression with Robust Sandwich SEs (Barros & Hirakata, 2003)
m_pr <- glm(first_trimester_pnc ~ early_preg_insured + maternal_age +
              foreign_born + low_income_fpl + edu_hs_or_less + race_ethnicity,
            data = analytic_df, family = poisson(link = "log"))

robust_vcov <- sandwich::vcovHC(m_pr, type = "HC0")
pr_test <- lmtest::coeftest(m_pr, vcov = robust_vcov)
est_log_pr <- pr_test["early_preg_insured", "Estimate"]
se_log_pr  <- pr_test["early_preg_insured", "Std. Error"]

cat("\n--- OR vs. PR Comparison (Common Outcome ~75%+) ---\n")
cat("Adjusted Odds Ratio (Logistic):      ",
    round(exp(coef(m_total)["early_preg_insured"]), 2), "\n")
cat("Adjusted Prevalence Ratio (Poisson): ",
    round(exp(est_log_pr), 2),
    sprintf("(95%% CI: %.2f - %.2f)\n",
            exp(est_log_pr - 1.96 * se_log_pr),
            exp(est_log_pr + 1.96 * se_log_pr)))

# Marginal Standardization: Adjusted Predicted Probabilities (0% to 100%)
cf_uninsured <- analytic_df |> mutate(early_preg_insured = 0L)
cf_insured   <- analytic_df |> mutate(early_preg_insured = 1L)

pred_p0 <- mean(predict(m_total, newdata = cf_uninsured, type = "response"))
pred_p1 <- mean(predict(m_total, newdata = cf_insured, type = "response"))
cat(sprintf("Adjusted Predicted Probability: Uninsured = %.1f%% | Insured = %.1f%% | Diff = +%.1f pp\n",
            100 * pred_p0, 100 * pred_p1, 100 * (pred_p1 - pred_p0)))

# --- STEP 6: Effect Modification (Interaction Term) ---------------------------
m_interact <- glm(first_trimester_pnc ~ early_preg_insured * lang_transit_barrier +
                    maternal_age + foreign_born + low_income_fpl + edu_hs_or_less + race_ethnicity,
                  data = analytic_df, family = binomial())

tidy(m_interact, conf.int = TRUE, exponentiate = TRUE) |>
  filter(str_detect(term, "early_preg_insured|lang_transit_barrier"))

# --- STEP 7: Intro GIS & Real Multnomah County ACS Data (Optional API Key) ----
# Run after getting a free U.S. Census API key: census_api_key("YOUR_KEY", install = TRUE)
# library(tidycensus)
# library(sf)
# mult_tracts <- get_acs(
#   geography = "tract",
#   state = "OR",
#   county = "Multnomah",
#   variables = c(
#     foreign_born = "B05002_013",
#     total_pop    = "B05002_001",
#     lep_spanish  = "C16001_005"
#   ),
#   year = 2024,
#   geometry = TRUE,
#   output = "wide"
# ) |>
#   mutate(pct_foreign_born = 100 * foreign_bornE / total_popE)
#
# ggplot(mult_tracts) +
#   geom_sf(aes(fill = pct_foreign_born), color = NA) +
#   scale_fill_viridis_c(option = "magma", direction = -1) +
#   labs(title = "Multnomah County Census Tracts: % Foreign-Born (ACS 2020-2024)",
#        fill = "% Foreign-Born") +
#   theme_void()