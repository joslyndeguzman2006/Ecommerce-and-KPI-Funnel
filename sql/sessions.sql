-- One row per session: funnel flags + revenue (duplicate purchases removed by transaction_id)
CREATE OR REPLACE TABLE `e-commerce-funnel-kpi.ga4.sessions` AS
WITH events AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params)
     WHERE key = 'ga_session_id') AS ga_session_id,
    event_name,
    event_timestamp,
    device.category AS device,
    geo.country AS country,
    traffic_source.medium AS first_touch_medium,
    ecommerce.purchase_revenue_in_usd AS revenue,
    ecommerce.transaction_id AS txn_id,
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
), events_dedup AS (
  SELECT *,
    event_name = 'purchase'
      AND txn_id IS NOT NULL AND txn_id != '(not set)'
      AND ROW_NUMBER() OVER (PARTITION BY event_name, txn_id ORDER BY event_timestamp) > 1
      AS is_dup_purchase
  FROM events
)
SELECT
  CONCAT(user_pseudo_id, '-', CAST(ga_session_id AS STRING)) AS session_key,
  user_pseudo_id,
  ga_session_id,
  TIMESTAMP_MICROS(MIN(event_timestamp)) AS session_start,
  DATE(TIMESTAMP_MICROS(MIN(event_timestamp))) AS session_date,
  ANY_VALUE(device) AS device,
  ANY_VALUE(country) AS country,
  ANY_VALUE(first_touch_medium) AS first_touch_medium,
  MAX(IF(event_name = 'view_item', 1, 0))         AS f_view_item,
  MAX(IF(event_name = 'add_to_cart', 1, 0))       AS f_add_to_cart,
  MAX(IF(event_name = 'begin_checkout', 1, 0))    AS f_begin_checkout,
  MAX(IF(event_name = 'add_shipping_info', 1, 0)) AS f_add_shipping_info,
  MAX(IF(event_name = 'add_payment_info', 1, 0))  AS f_add_payment_info,
  MAX(IF(event_name = 'purchase', 1, 0))          AS f_purchase,
  COALESCE(SUM(IF(event_name = 'purchase', revenue, NULL)), 0) AS revenue_usd
FROM events_dedup
WHERE ga_session_id IS NOT NULL
  AND NOT is_dup_purchase
GROUP BY user_pseudo_id, ga_session_id
