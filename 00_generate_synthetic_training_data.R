# ==============================================================================
# 00_generate_synthetic_training_data.R
# Purpose: Generate deterministic synthetic individual-level training data
#          modeled on Oregon PRAMS / OHP variables for RStudio practice ONLY.
# Warning: NEVER present outputs from this dataset as real Portland/Oregon data.
# ==============================================================================

if (!dir.exists("data")) dir.create("data", recursive = TRUE)

set.seed(20270101)
n <- 1800

# Helper inverse-logit
expit <- function(x) 1 / (1 + exp(-x))

# 1. Pre-exposure covariates & confounders
maternal_age <- round(pmin(44, pmax(16, rnorm(n, mean = 29.4, sd = 5.6))))
race_ethnicity <- sample(
  c("NH_White", "Hispanic_Latina", "NH_Asian_PI", "NH_Black", "Multiracial_AIAN"),
  size = n, replace = TRUE, prob = c(0.55, 0.20, 0.11, 0.08, 0.06)
)

p_fb <- ifelse(race_ethnicity %in% c("Hispanic_Latina", "NH_Asian_PI"), 0.44, 0.07)
foreign_born <- rbinom(n, 1, p_fb)

p_lowinc <- expit(-0.65 + 0.75 * foreign_born +
                    0.65 * (race_ethnicity %in% c("Hispanic_Latina", "NH_Black", "Multiracial_AIAN")) -
                    0.04 * (maternal_age - 28))
low_income_fpl <- rbinom(n, 1, p_lowinc)

p_edu <- expit(-1.05 + 0.90 * low_income_fpl + 0.55 * foreign_born)
edu_hs_or_less <- rbinom(n, 1, p_edu)

parity_multiparous <- rbinom(n, 1, expit(-0.5 + 0.11 * (maternal_age - 25)))

# Severe language / transit / childcare barrier (effect modifier)
p_barrier <- expit(-2.2 + 1.45 * foreign_born + 0.95 * low_income_fpl + 0.45 * edu_hs_or_less)
lang_transit_barrier <- rbinom(n, 1, p_barrier)

# 2. Primary Exposure (X): Early-pregnancy insurance coverage
p_insured <- expit(2.15 - 0.95 * foreign_born - 0.75 * low_income_fpl - 0.45 * edu_hs_or_less)
early_preg_insured <- rbinom(n, 1, p_insured)

early_ins_type <- ifelse(
  early_preg_insured == 0, "Uninsured",
  ifelse(
    low_income_fpl == 0,
    sample(c("Private", "OHP_CCO"), n, replace = TRUE, prob = c(0.84, 0.16)),
    ifelse(
      foreign_born == 1,
      sample(c("Healthier_OR_OpenCard_Sim", "OHP_CCO", "Private"), n, replace = TRUE, prob = c(0.42, 0.45, 0.13)),
      sample(c("OHP_CCO", "Private"), n, replace = TRUE, prob = c(0.76, 0.24))
    )
  )
)

# 3. Downstream Mediator: Clinic / Open Card acceptance & wait delay (>3 weeks)
# Note: Occurs AFTER insurance/network type is set
p_wait <- expit(-1.55 - 0.85 * early_preg_insured +
                  0.65 * (early_ins_type == "Healthier_OR_OpenCard_Sim") +
                  0.70 * lang_transit_barrier)
clinic_wait_barrier <- rbinom(n, 1, p_wait)

# 4. Primary Outcome (Y): First-trimester prenatal care initiation
# Notice built-in:
#   - True positive direct + mediated effect of early_preg_insured
#   - Interaction (effect modification): coverage benefit is attenuated when lang_transit_barrier == 1
#   - Confounding by low_income_fpl, edu_hs_or_less, foreign_born, maternal_age
lin_pred_pnc <- 0.95 +
  1.15 * early_preg_insured -
  0.55 * lang_transit_barrier -
  0.60 * (early_preg_insured * lang_transit_barrier) - # Effect modification!
  0.90 * clinic_wait_barrier -                         # Mediator pathway!
  0.45 * low_income_fpl -
  0.35 * edu_hs_or_less -
  0.25 * foreign_born +
  0.02 * (maternal_age - 28)

true_first_tri <- rbinom(n, 1, expit(lin_pred_pnc))

# Generate visit month (1-3 if 1st tri; 4-8 or 88 = no care if 0)
first_visit_month <- ifelse(
  true_first_tri == 1,
  sample(1:3, n, replace = TRUE, prob = c(0.28, 0.46, 0.26)),
  sample(c(4, 5, 6, 7, 8, 88), n, replace = TRUE, prob = c(0.42, 0.25, 0.15, 0.08, 0.04, 0.06))
)

# Realistic informative missingness (~2.8% unknown coded as 99 or NA, slightly higher if barrier/uninsured)
p_miss <- expit(-4.1 + 0.85 * (1 - early_preg_insured) + 0.65 * lang_transit_barrier)
is_miss <- rbinom(n, 1, p_miss)
first_visit_month[is_miss == 1] <- sample(c(99, NA_integer_), sum(is_miss == 1), replace = TRUE)

# 5. Delivery Payer Temporal Trap (many early uninsured enroll in OHP before delivery!)
delivery_payer_bc <- ifelse(
  early_ins_type == "Private", "Private",
  ifelse(
    early_preg_insured == 1, "Medicaid_OHP",
    ifelse(runif(n) < 0.72, "Medicaid_OHP", "SelfPay_Other")
  )
)

# 6. Downstream birth outcome
p_ptb <- expit(-2.45 - 0.25 * true_first_tri + 0.30 * low_income_fpl + 0.02 * abs(maternal_age - 29))
preterm_birth <- rbinom(n, 1, p_ptb)

df_syn <- data.frame(
  record_id = sprintf("SYN_%04d", 1:n),
  SYNTHETIC_TRAINING_ONLY = TRUE,
  maternal_age = maternal_age,
  race_ethnicity = race_ethnicity,
  foreign_born = foreign_born,
  low_income_fpl = low_income_fpl,
  edu_hs_or_less = edu_hs_or_less,
  early_preg_insured = early_preg_insured,
  early_ins_type = early_ins_type,
  delivery_payer_bc = delivery_payer_bc,
  lang_transit_barrier = lang_transit_barrier,
  clinic_wait_barrier = clinic_wait_barrier,
  first_visit_month = first_visit_month,
  parity_multiparous = parity_multiparous,
  preterm_birth = preterm_birth,
  stringsAsFactors = FALSE
)

write.csv(df_syn, "data/synthetic_prams_ohp_multnomah.csv", row.names = FALSE)
cat("Created data/synthetic_prams_ohp_multnomah.csv with", nrow(df_syn), "synthetic rows.\n")