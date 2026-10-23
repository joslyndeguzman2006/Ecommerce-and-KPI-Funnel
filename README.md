# E-commerce Funnel & KPI Analysis (GA4 Google Merchandise Store)

Analysis of the public GA4 export `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
(Nov 1 2020 – Jan 31 2021) in BigQuery Standard SQL + Python.

## Status
- [x] Sessions table (`sql/sessions.sql`): one row per session, funnel flags, deduplicated revenue
- [x] Data-quality checks (NULL session ids, placeholder values, duplicate purchases)
- [x] Checkout funnel by device (add_to_cart excluded from strict chain: under-tracked)
- [ ] Weekly retention cohorts
- [ ] Product-category conversion
- [ ] Hypothesis test (mobile vs desktop session purchase rate)
- [ ] KPI framework
- [ ] Looker Studio dashboard
- [ ] Write-up & recommendation

## Files
- `analysis.ipynb`: queries (run via `google-cloud-bigquery` / `pandas_gbq`) and results
- `sql/sessions.sql`: SQL that builds the sessions table
