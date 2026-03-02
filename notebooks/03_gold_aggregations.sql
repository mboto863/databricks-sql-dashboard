-- Databricks notebook source
USE CATALOG demo_mboto;
USE SCHEMA gstore_demo;

-- COMMAND ----------

-- Daily Orders & Revenue
CREATE OR REPLACE TABLE gold_daily_orders_revenue
USING DELTA AS
WITH daily AS (
  SELECT
    event_date,
    -- This counts the sessions where the user made a purchase order (can be of several items)
    COUNT(DISTINCT CASE WHEN lower(event_type) = 'purchase' THEN ga_session_id END) AS orders,
    -- This counts number of items sold.
    COUNT_IF(lower(event_type) = 'purchase') AS items_sold,
    SUM(CASE WHEN lower(event_type) = 'purchase' THEN revenue_usd ELSE 0 END) AS revenue_usd
  FROM silver_events_enriched
  GROUP BY event_date
)
SELECT
  event_date,
  orders,
  items_sold,
  revenue_usd,
  CASE WHEN orders > 0 THEN revenue_usd / orders ELSE NULL END AS avg_order_value_usd
FROM daily;

-- COMMAND ----------

-- Counting the events and conversion rates.
CREATE OR REPLACE TABLE gold_funnel_daily
USING DELTA AS
WITH f AS (
  SELECT
    event_date,
    COUNT_IF(lower(event_type) = 'add_to_cart')     AS add_to_cart_events,
    COUNT_IF(lower(event_type) = 'begin_checkout')  AS begin_checkout_events,
    COUNT_IF(lower(event_type) = 'purchase')        AS purchase_events
  FROM silver_events_enriched
  GROUP BY event_date
)
SELECT
  event_date,
  add_to_cart_events,
  begin_checkout_events,
  purchase_events,
  CASE WHEN add_to_cart_events > 0
    THEN purchase_events * 1.0 / add_to_cart_events
    ELSE NULL END AS cart_to_purchase_cr,
  CASE WHEN begin_checkout_events > 0
    THEN purchase_events * 1.0 / begin_checkout_events
    ELSE NULL END AS checkout_to_purchase_cr
FROM f;

-- COMMAND ----------

-- Product Performance
CREATE OR REPLACE TABLE gold_product_performance
USING DELTA AS
SELECT
  item_id,
  item_name,
  COALESCE(item_variant, 'standard')                                 AS item_variant,
  COUNT_IF(lower(event_type) = 'purchase')                           AS units_sold,
  SUM(CASE WHEN lower(event_type) = 'purchase' THEN revenue_usd END) AS revenue_usd,
  AVG(CASE WHEN lower(event_type) = 'purchase' THEN price_usd END)   AS avg_price_usd
FROM silver_events_enriched
GROUP BY item_id, item_name, COALESCE(item_variant, 'standard');

-- COMMAND ----------

-- Device Performance
CREATE OR REPLACE TABLE gold_device_performance
USING DELTA AS
SELECT
  LOWER(device_type) AS device_type,
  COUNT(DISTINCT CASE WHEN lower(event_type) = 'purchase' THEN ga_session_id END) AS orders,
  COUNT_IF(lower(event_type) = 'purchase')                                        AS items_sold,
  SUM(CASE WHEN lower(event_type) = 'purchase' THEN revenue_usd END)              AS revenue_usd
FROM silver_events_enriched
GROUP BY LOWER(device_type);

-- COMMAND ----------

-- Global KPIs
CREATE OR REPLACE TABLE gold_kpis
USING DELTA AS
WITH base AS (
  SELECT
    COUNT(DISTINCT CASE WHEN lower(event_type) = 'purchase' THEN ga_session_id END) AS orders,
    COUNT_IF(lower(event_type) = 'purchase')                                        AS items_sold,
    SUM(CASE WHEN lower(event_type) = 'purchase' THEN revenue_usd END)              AS revenue_usd
  FROM silver_events_enriched
)
SELECT
  orders,
  items_sold,
  revenue_usd,
  CASE WHEN orders > 0 THEN revenue_usd / orders ELSE NULL END AS avg_order_value_usd
FROM base;

-- COMMAND ----------

