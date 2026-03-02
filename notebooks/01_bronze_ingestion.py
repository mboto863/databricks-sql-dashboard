# Databricks notebook source
# MAGIC %sql
# MAGIC -- Dataset: Google Merchandise Store Analytics (3 months)
# MAGIC -- Source tables: events1.csv, items.csv, users.csv
# MAGIC -- Dataset described on Kaggle (https://www.kaggle.com/datasets/mexwell/google-merchandise-sales-data/data)
# MAGIC USE CATALOG demo_mboto;
# MAGIC CREATE SCHEMA IF NOT EXISTS gstore_demo;
# MAGIC USE SCHEMA gstore_demo;
# MAGIC
# MAGIC

# COMMAND ----------

# MAGIC %sql
# MAGIC CREATE OR REPLACE TABLE bronze_events_raw (
# MAGIC   user_id STRING,
# MAGIC   ga_session_id STRING,
# MAGIC   country STRING,
# MAGIC   device STRING,
# MAGIC   type  STRING,
# MAGIC   item_id STRING,
# MAGIC   date  STRING
# MAGIC ) USING DELTA;
# MAGIC
# MAGIC CREATE OR REPLACE TABLE bronze_items_raw (
# MAGIC     id  STRING,
# MAGIC     name  STRING,
# MAGIC     brand  STRING,
# MAGIC     variant STRING,
# MAGIC     category  STRING,
# MAGIC     price_in_usd  STRING
# MAGIC ) USING DELTA;
# MAGIC
# MAGIC CREATE OR REPLACE TABLE bronze_users_raw (
# MAGIC   id  STRING,
# MAGIC   ltv STRING,
# MAGIC   date  STRING
# MAGIC ) USING DELTA;

# COMMAND ----------

# Base path for the managed volume
base_path = "/Volumes/demo_mboto/gstore_demo/google_merch"

events_path = f"{base_path}/events1.csv"
items_path = f"{base_path}/items.csv"
users_path = f"{base_path}/users.csv"

paths = {
    "bronze_events_raw": events_path,
    "bronze_items_raw": items_path,
    "bronze_users_raw": users_path
}

for table, path in paths.items():
    print(f"Loading {table} from {path}")
    spark.sql(f"""
              COPY INTO demo_mboto.gstore_demo.{table}
              FROM '{path}'
              FILEFORMAT = CSV
              FORMAT_OPTIONS ('header'='true');
            """)
    

# COMMAND ----------

# MAGIC %sql
# MAGIC -- Data Validation
# MAGIC SELECT COUNT(*) AS event_rows FROM bronze_events_raw;
# MAGIC

# COMMAND ----------

# MAGIC %sql
# MAGIC SELECT COUNT(*) AS item_rows FROM bronze_items_raw;

# COMMAND ----------

# MAGIC %sql
# MAGIC SELECT COUNT(*) AS user_rows FROM bronze_users_raw;

# COMMAND ----------

# MAGIC %sql
# MAGIC -- Preview raw content
# MAGIC SELECT * FROM bronze_events_raw LIMIT 20;

# COMMAND ----------

# MAGIC %sql
# MAGIC SELECT * FROM bronze_items_raw LIMIT 20;

# COMMAND ----------

# MAGIC %sql
# MAGIC SELECT * FROM bronze_users_raw LIMIT 20;