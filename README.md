# E-commerce Funnel & KPI Analysis (GA4 Google Merchandise Store)

Analysis of the public GA4 export `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
(Nov 1 2020 – Jan 31 2021) in BigQuery Standard SQL + Python: 4,295,584 events, 270,154 users
(`user_pseudo_id`, i.e. browsers/devices, not people), 360,129 sessions. Obfuscated sample: patterns are
real, totals aren't the store's actual revenue.

## Status
- [x] Sessions table (`sql/sessions.sql`): one row per session, funnel flags, deduplicated revenue
- [x] Data-quality checks (NULL session ids, placeholder values, duplicate purchases)
- [x] Checkout funnel by device (add_to_cart excluded from strict chain: under-tracked)
- [x] Weekly retention cohorts (`sql/retention_cohorts.sql`): holiday cohorts' week-1 retention 4.19% vs 6.22% for early November (one-sided z-test, p < 0.001; holds without the Nov 1 cohort)
- [x] Hypothesis test (mobile vs desktop session purchase rate): 1.39% vs 1.31%, two-sided p = 0.051, no significant difference
- [x] KPI framework (`04_kpi_framework.ipynb`): revenue per session $1.00 (north star), session conversion 1.36%, checkout completion 42.9%, AOV $73.82 (guardrail); Nov 1 2020 – Jan 23 2021, because revenue is missing for most purchases from Jan 26
- [ ] Tableau dashboard (`Ecommerce KPI Funnel.twbx`)
- [ ] Write-up & recommendation

## Files
- `01_sessions_and_funnel.ipynb`: sessions table build, data-quality checks, checkout funnel, dataset size
- `02_retention_cohorts.ipynb`: weekly retention cohorts
- `03_hypothesis_test.ipynb`: mobile vs desktop significance test
- `04_kpi_framework.ipynb`: KPI framework, weekly KPIs, revenue data-quality check
- `05_dashboard_prep.ipynb`: BigQuery view (`ga4.sessions_dashboard`, through Jan 23 2021) and cohort table (`ga4.retention_cohorts`) for the Tableau dashboard
- `sql/sessions.sql`: SQL that builds the sessions table
- `sql/retention_cohorts.sql`: weekly retention cohort table
