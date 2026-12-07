# SYNTHETIC_DATA_DICTIONARY.md — RStudio Training Dataset ONLY

**File:** `data/synthetic_prams_ohp_multnomah.csv` (`n = 1,800` simulated births; `set.seed(20270101)`)
**HARD GUARDRAIL:** Every row carries `SYNTHETIC_TRAINING_ONLY = TRUE`. Simulated to reflect plausible Oregon PRAMS + OHP structures for statistical coding mastery ONLY. **Never cite these numbers as real Portland, Multnomah County, or Oregon empirical findings.**

| Variable | Type / Coding | Epidemiological Role (Component 1 DAG) | Notes & Traps |
| :--- | :--- | :--- | :--- |
| `record_id` | Character (`SYN_0001`...) | Identifier | Synthetic row ID |
| `SYNTHETIC_TRAINING_ONLY` | Logical (`TRUE`) | Data Firewall Flag | Prevents accidental reporting as real data |
| `maternal_age` | Numeric (16–44 yrs) | Confounder | Continuous; also inspect nonlinear/binned forms |
| `race_ethnicity` | Factor (`NH_White`, `Hispanic_Latina`, `NH_Black`, `NH_Asian_PI`, `Multiracial_AIAN`) | Structural Equity Stratum / Confounder Proxy | Captures structural racism & access disparities, not biology |
| `foreign_born` | Binary (`1 = Foreign-born`, `0 = U.S.-born`) | Confounder (Nativity) | Distinct from legal/immigration status (`immig_barrier_proxy`) |
| `low_income_fpl` | Binary (`1 = ≤200% FPL`, `0 = >200% FPL`) | Confounder | SES indicator |
| `edu_hs_or_less` | Binary (`1 = ≤HS/GED`, `0 = >HS`) | Confounder | SES / health literacy proxy |
| `early_preg_insured` | Binary (`1 = Insured pre-pregnancy or Months 1–3`, `0 = Uninsured in early pregnancy`) | **Primary Exposure (X)** | Correctly precedes 1st-trimester initiation window |
| `early_ins_type` | Factor (`Private`, `OHP_CCO`, `Healthier_OR_OpenCard_Sim`, `Uninsured`) | Sub-exposure Type | Tests whether coverage type differs |
| `delivery_payer_bc` | Factor (`Private`, `Medicaid_OHP`, `SelfPay_Other`) | **Temporal Trap (Do NOT use as X!)** | Simulates uninsured early-pregnancy patients enrolling in OHP at Month 5–9 |
| `lang_transit_barrier` | Binary (`1 = Severe LEP or >45 min transit/childcare barrier`, `0 = None/Minimal`) | **Effect Modifier** | Attenuates the gain from having insurance |
| `clinic_wait_barrier` | Binary (`1 = Delayed >3 wks for clinic/network acceptance`, `0 = Timely slot`) | **Mediator (Do NOT adjust for total effect!)** | Driven partly by insurance/network acceptance |
| `first_visit_month` | Integer (`1–9`, `88 = No care`, `99 = Unknown/Missing`, `NA`) | Raw Initiation Timing | Must audit `99` and `NA` before binary recode! |
| `first_trimester_pnc` | Derived in R (`1 = Months 1–3`, `0 = Months 4–9 or No care`, `NA = Unknown`) | **Primary Outcome (Y)** | Computed cleanly in `01_session2_applied_epi_pipeline.R` |
| `parity_multiparous` | Binary (`1 = ≥1 prior birth`, `0 = Nulliparous`) | Covariate | Included for descriptive completeness |
| `preterm_birth` | Binary (`1 = <37 weeks`, `0 = ≥37 weeks`) | Downstream Perinatal Outcome | Downstream consequence (never adjust when modeling PNC!) |