-- Weekly retention cohorts: one row per (cohort_week, weeks_since_first).
-- Weeks start Sunday. Cohorts after 2021-01-17 are dropped because their week 1 is not fully in the data.
-- Note: the last week of each cohort (2021-01-31) has only one day of data, so its rate is understated.
WITH user_weeks AS (
  -- Step 1: one row per user per week they were active.
  SELECT DISTINCT
    user_pseudo_id,
    DATE_TRUNC(session_date, WEEK) AS session_week
  FROM `e-commerce-funnel-kpi.ga4.sessions`
  WHERE user_pseudo_id IS NOT NULL
),

cohorts AS (
  -- Step 2: add each user's cohort_week (first active week) with a window function
  SELECT
    user_pseudo_id,
    session_week,
    MIN(session_week) OVER (PARTITION BY user_pseudo_id) AS cohort_week
  FROM user_weeks
),

cohort_activity AS (
  -- Step 3: how many weeks after their first week is each active week?
  SELECT
    cohort_week,
    DATE_DIFF(session_week, cohort_week, WEEK) AS weeks_since_first,
    COUNT(DISTINCT user_pseudo_id) AS active_users
  FROM cohorts
  GROUP BY cohort_week, weeks_since_first
)

-- Step 4: divide by the cohort's week-0 size
SELECT
  cohort_week,
  weeks_since_first,
  active_users,
  MAX(active_users) OVER (PARTITION BY cohort_week) AS cohort_size,
  SAFE_DIVIDE(active_users, MAX(active_users) OVER (PARTITION BY cohort_week)) AS retention_rate
FROM cohort_activity
WHERE cohort_week <= DATE '2021-01-17'
ORDER BY cohort_week, weeks_since_first;
