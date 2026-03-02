-- Databricks notebook source
USE CATALOG demo_mboto;
USE SCHEMA gstore_demo;

-- COMMAND ----------

-- Silver Events Table
CREATE OR REPLACE TABLE silver_events USING DELTA AS
SELECT
  -- rename for clarity
  type AS event_type,
  TRY_CAST(user_id AS INT) AS user_id,
  TRY_CAST(ga_session_id AS INT) AS ga_session_id,
  TRY_CAST(item_id AS INT) AS item_id,

  -- normalize device types
  LOWER(TRIM(device)) AS device_type,

  -- parse timestamp
  TRY_TO_TIMESTAMP(date) AS event_timestamp,

  -- derive useful components
  DATE(TRY_TO_TIMESTAMP(date)) AS event_date,
  HOUR(TRY_TO_TIMESTAMP(date)) AS event_hour

FROM bronze_events_raw
WHERE type IS NOT NULL
AND user_id IS NOT NULL
AND TRY_TO_TIMESTAMP(date) IS NOT NULL;

-- COMMAND ----------

-- Silver Items Table
CREATE OR REPLACE TABLE silver_items USING DELTA AS
SELECT
  TRY_CAST(id AS INT) AS item_id,
  name AS item_name,
  brand AS item_brand,
  variant AS item_variant,
  category AS item_category,
  TRY_CAST(price_in_usd AS DOUBLE) AS price_usd

FROM bronze_items_raw
WHERE id IS NOT NULL;


-- COMMAND ----------

-- Silver Users Table
CREATE OR REPLACE TABLE silver_users USING DELTA AS
SELECT
  TRY_CAST(id AS INT) AS user_id,
  TRY_CAST(ltv AS DOUBLE) AS lifetime_value_usd,
  TRY_TO_TIMESTAMP(date) AS user_profile_date

FROM bronze_users_raw
WHERE id IS NOT NULL
AND TRY_TO_TIMESTAMP(date) IS NOT NULL;

-- COMMAND ----------

-- Silver Events Enriched Table
CREATE OR REPLACE TABLE silver_events_enriched USING DELTA AS
SELECT
  e.user_id,
  e.ga_session_id,
  e.item_id,

  e.event_type,
  e.device_type,
  e.event_timestamp,
  e.event_date,
  e.event_hour,

  -- item enrichment
  i.item_name,
  i.item_brand,
  i.item_variant,
  i.item_category,
  i.price_usd,

  -- user enrichment
  u.lifetime_value_usd,
  u.user_profile_date,

  -- revenue calculation for purchase events only
  CASE
    WHEN LOWER(e.event_type) = 'purchase'
    THEN i.price_usd
    ELSE 0
  END AS revenue_usd


FROM silver_events e
LEFT JOIN silver_items i -- we want to have all the events
  ON e.item_id = i.item_id
LEFT JOIN silver_users u
  ON e.user_id = u.user_id;

-- COMMAND ----------

-- Validations
SELECT COUNT(*) AS total_enriched_rows FROM silver_events_enriched;

-- COMMAND ----------

SELECT
  COUNT(CASE WHEN item_name IS NULL THEN 1 END) AS missing_item_info,
  COUNT(CASE WHEN lifetime_value_usd IS NULL THEN 1 END) AS missing_user_info
FROM silver_events_enriched;

-- COMMAND ----------

SELECT * FROM silver_events_enriched LIMIT 25;