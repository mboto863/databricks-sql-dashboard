-- Databricks notebook source
USE CATALOG demo_mboto;
USE SCHEMA gstore_demo;

-- COMMAND ----------

-- ===================
-- KPIS (TILE VISUALS)
-- ===================

-- COMMAND ----------

-- Total Revenue
SELECT revenue_usd AS total_revenue_usd
FROM gold_kpis;

-- COMMAND ----------

-- Total Orders
SELECT orders AS total_orders
FROM gold_kpis;

-- COMMAND ----------

-- Total Items Sold
SELECT items_sold AS total_items_sold
FROM gold_kpis;

-- COMMAND ----------

SELECT avg_order_value_usd
FROM gold_kpis;

-- COMMAND ----------

-- ==================================
-- TIME SERIES VISUALS (LINE CHART)
-- ==================================

-- COMMAND ----------

-- Daily Revenue (line chart)
SELECT
  event_date,
  revenue_usd
FROM gold_daily_orders_revenue
ORDER BY event_date;

-- COMMAND ----------

-- Daily Orders (line chart)
SELECT
  event_date,
  orders
FROM gold_daily_orders_revenue
ORDER BY event_date;

-- COMMAND ----------

-- Daily Average Order Value
SELECT
  event_date,
  avg_order_value_usd
FROM gold_daily_orders_revenue
ORDER BY event_date;

-- COMMAND ----------

-- ===============
-- FUNNEL ANALYSIS
-- ===============

-- COMMAND ----------

-- Funnel counts per day
SELECT
  event_date,
  add_to_cart_events,
  begin_checkout_events,
  purchase_events
FROM gold_funnel_daily
ORDER BY event_date;

-- COMMAND ----------

-- Funnel conversion rates (line or table)
SELECT
  event_date,
  cart_to_purchase_cr,
  checkout_to_purchase_cr
FROM gold_funnel_daily
ORDER BY event_date;

-- COMMAND ----------

-- =================================
-- PRODUCT PERFORMANCE (BAR CHARTS)
-- =================================

-- COMMAND ----------

-- Top 15 Products by Revenue (horizontal bar)
SELECT
  item_name,
  SUM(revenue_usd) AS revenue_usd
FROM gold_product_performance
GROUP BY item_variant, item_name
ORDER BY revenue_usd DESC
LIMIT 15;

-- COMMAND ----------

-- Top 15 Products by Units Sold
SELECT
  item_name,
  SUM(units_sold) AS units_sold
FROM gold_product_performance
GROUP BY item_variant, item_name
ORDER BY units_sold DESC
LIMIT 15;


-- COMMAND ----------

-- ===============================
-- DEVICE PERFORMANCE (PIE OR BAR)
-- ===============================

-- COMMAND ----------

-- Device Revenue
SELECT
  device_type,
  revenue_usd
FROM gold_device_performance
ORDER BY revenue_usd DESC;

-- COMMAND ----------

-- Device Orders
SELECT
  device_type,
  orders
FROM gold_device_performance
ORDER BY orders DESC;

-- COMMAND ----------

-- ==================
-- EXTRA
-- ==================

-- COMMAND ----------

-- Items Sold per Day
SELECT
  event_date,
  items_sold
FROM gold_daily_orders_revenue
ORDER BY event_date;

-- COMMAND ----------

-- Revenue by Hour of Day
SELECT
  event_hour,
  SUM(revenue_usd) AS revenue_usd
FROM silver_events_enriched
WHERE lower(event_type) = 'purchase'
GROUP BY event_hour;

-- COMMAND ----------

-- Revenue by Item Variant
SELECT
  item_variant,
  SUM(revenue_usd) AS revenue_usd
FROM gold_product_performance
GROUP BY item_variant
ORDER BY revenue_usd DESC;

-- COMMAND ----------

