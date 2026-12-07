# MISSION.md — MPH Self-Study Studio Workspace (Corrected Revision)
**Student:** Pace University MPH Candidate
**Project Title:** Does Health Coverage Translate Into Earlier Prenatal Care? — Portland, Oregon
**Final Deliverable:** Graduate-level Desktop Health Impact Assessment (HIA) featuring a **one-page OHA/Multnomah County Executive Policy Brief** + **Technical Appendix** + Reproducible R Training/Descriptive Scripts (APA 7)
**Additional Pace Course Rubric Requirements:** `[UNCONFIRMED — INSERT COURSE-SPECIFIC PAGE LIMITS OR GRADING WEIGHTS ONCE PROVIDED]`
**Primary Policy Audience:** Oregon Health Authority (OHA) & Multnomah County Health Department
**Secondary Stakeholders (Proposed Engagement):** Health Share of Oregon, Portland-area FQHCs, OHSU, prenatal providers, midwives/doulas, CHWs, WIC, immigrant/refugee-serving CBOs, interpretation/NEMT partners, and birthing people.

---

## 1. Dual Research & Policy Architecture

### Component 1 — Empirical Observational Analysis (Historical Baseline: 2019–Latest Final Data)
- **Primary Research Question:** Is early-pregnancy or pre-pregnancy health insurance coverage **associated** with initiating prenatal care during the first trimester (months 1–3) among pregnant individuals residing in **Multnomah County, Oregon** (using Oregon statewide as a descriptive benchmark, and labeling any City of Portland results separately)?
- **Exposure Alignment & Measurement Guardrails:**
  - Exposure must be aligned **prior to or during the first prenatal visit window** (pre-pregnancy or early-pregnancy insurance). **Delivery payer** on birth certificates must NOT be used as a proxy for early-pregnancy coverage.
  - Strictly distinguish **nativity** (U.S.-born vs. foreign-born), **legal/immigration status**, and **direct income vs. socioeconomic proxies**.
  - **Outcome Coding:** First-trimester initiation = `1` (months 1–3 per source coding); later initiation (month 4+) or **no prenatal care** = `0` (**no care is included in the known-timing denominator**); missing/unknown timing is separated and audited independently. Keep **Kotelchuck APNCU / Healthy People 2030 MICH-08** analytically distinct from first-trimester initiation alone, and avoid citing unverified local percentages.
- **Data Access Reality:** Public aggregate tables (CDC WONDER, OHA Vital Statistics, ACS, OHIS) support **descriptive comparisons** only. Individual-level Oregon PRAMS and Medicaid claims access is **UNCONFIRMED** (subject to DUA approval). Simulated R outputs are **for statistical methods training ONLY** and must never be reported as empirical findings.
- **Estimands & Causal Hygiene:** Explain **Odds Ratios (OR)** and **Prevalence Ratios (PR)** as distinct estimands (for a comparable common binary outcome, the OR is generally farther from the null than the PR). Avoid interpreting a mediator-adjusted regression coefficient as a causal "direct effect" without acknowledging strong sequential-ignorability / unmeasured mediator–outcome confounding assumptions.

### Component 2 — Prospective Health Impact Assessment (2027–2029 Monitoring Horizon)
- **Live Policy Decision Screened:** Should OHA and Multnomah County add targeted **prenatal continuity and navigation safeguards** (**Alternative B: Enhanced Implementation**) to **Routine Implementation (Alternative A)** for the January 1, 2027 transition of **Healthier Oregon members not already on Open Card** from CCOs to OHP Open Card (FFS)?
- **Verified Policy Baseline & Existing Supports (OHA, Sept.–Nov. 2026):**
  - Per OHA's HR1 FAQ (`HR1-FAQ.pdf#page=29`), all Healthier Oregon members *not already on Open Card* move to OHP Open Card on **January 1, 2027**. **Covered OHP benefits continue unchanged, but providers may change.**
  - **Existing OHA Transition Supports (Checked Before Defining Additions):** OAR 410-141-3850 transition guidance already establishes CCO Tier-2 "priority population" identification and warm handoffs to **Acentra Health** (and CareOregon Tribal Care Coordination), **NEMT** 90-day advance scheduling and brokerage warm handoffs, OAR 410-120-0001 interpreter rules, `800-562-4620` Open Card Care Coordination, and `OHPOpenCard.org`. Alternative B specifically targets remaining gaps (e.g., undisclosed/newly pregnant members missed by pre-transition CCO lists, live Multnomah OB Open Card intake verification, embedded CHW/doula navigation, and Open Card FFS prenatal monitoring).
  - **Distinction from Work-Rule & Retroactive Coverage Enforcement (`Federal-Changes.aspx`):** Work/activity rules (ages 19–64) formally begin January 1, 2027, **phased in by application or renewal dates** (reaching some members in 2028, with proof calendars starting in 2028), and **exempt pregnant people**. Separately, starting January 1, 2027, **retroactive OHP coverage shortens** from 3 months to **1 month** for most non-exempt adults 19–64 and **up to 2 months** for pregnant people, children, adults >65, and disability-qualifying members.

---

## 2. HIA Rigor, Assessment Criteria & Monitoring Standards

- **6 HIA Stages:** Screening, Scoping, Assessment, Recommendations, Reporting, Monitoring & Evaluation.
- **SOPHIA MEPS Transparency:** Stakeholder/community participation in this desktop MPH project is **proposed** (not conducted). All metric exclusions, data availability, and exact sources must be verified before calling any finding established.
- **7 Assessment Criteria (Routine vs. Enhanced):** Direction · Magnitude · Severity · Likelihood · Distribution (Equity) · Uncertainty · Feasibility.
- **270-Minute Schedule (Unconfirmed Completion Until Logged by Learner):**
  - Session 1 (Planned: 75m Core + 15m Bedtime Retrieval = 90m)
  - Session 2 (Planned: 75m Core + 15m Bedtime Retrieval = 90m)
  - Session 3 (Planned: 75m Core + 15m Bedtime Retrieval = 90m)
  - **Total Planned Active Time:** 225m Core + 45m Retrieval = **270 minutes (4.5 hours)** · English lessons and expandable technical explanations.