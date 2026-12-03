-- =====================================================================
-- Phase 2 · Step 3 — External stage on S3 + CSV file format
-- PRACTICE VERSION: the stage uses AWS access keys (no storage integration).
-- =====================================================================
USE ROLE ACCOUNTADMIN;
USE DATABASE ZOMATO;
USE SCHEMA RAW;

-- Plain CSV (manual upload, no gzip). Files KEEP their header row -> SKIP_HEADER = 1.
-- Comment fields (reviews) contain commas but are quoted, so keep the quote char.
CREATE OR REPLACE FILE FORMAT ZOMATO.RAW.CSV_FMT
  TYPE = 'CSV'
  COMPRESSION = 'AUTO'                       -- plain CSV (also fine if you ever switch to .gz)
  FIELD_DELIMITER = ','
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  SKIP_HEADER = 1                            -- skip the header row your CSVs still have
  EMPTY_FIELD_AS_NULL = TRUE
  NULL_IF = ('', '\\N', 'NULL')
  TRIM_SPACE = FALSE
  ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE;   -- messy source rows (e.g. food.csv missing a
                                            -- trailing field) NULL-fill instead of aborting

--   YOUR_ACCESS_KEY_ID  = AccessKeyId printed by `aws iam create-access-key`
--   YOUR_SECRET_KEY     = SecretAccessKey printed by the same command
-- Do NOT commit this file to GitHub once the real keys are in it.
-- Upload one CSV per folder:  raw/restaurants/  raw/users/  raw/food/  raw/menu/
--                             raw/orders/  raw/order_items/  raw/reviews/
CREATE OR REPLACE STAGE ZOMATO.RAW.ZOMATO_RAW_STAGE
  URL = 's3://data-livraison-app-pipeline/raw/'
  CREDENTIALS = (AWS_KEY_ID = 'YOUR_ACCESS_KEY_ID' AWS_SECRET_KEY = 'YOUR_SECRET_KEY')
  FILE_FORMAT = ZOMATO.RAW.CSV_FMT;

-- Let the dbt role use the stage and the file format.
GRANT USAGE ON FILE FORMAT ZOMATO.RAW.CSV_FMT          TO ROLE DBT_ROLE;
GRANT USAGE ON STAGE       ZOMATO.RAW.ZOMATO_RAW_STAGE TO ROLE DBT_ROLE;

-- Confirm Snowflake can see your files (should list the seven table folders).
LIST @ZOMATO.RAW.ZOMATO_RAW_STAGE;