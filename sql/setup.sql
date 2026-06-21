-- ============================================
-- CoCo Desktop ハンズオン: 環境セットアップ
-- ============================================
-- Snowsight で ACCOUNTADMIN として事前に実行してください。
-- 所要時間: 約2分
-- ============================================

USE ROLE ACCOUNTADMIN;

-- ============================================
-- 1. ロールの作成と権限付与
-- ============================================

CREATE OR REPLACE ROLE COCO_HANDSON_ROLE;
GRANT CREATE WAREHOUSE ON ACCOUNT TO ROLE COCO_HANDSON_ROLE;
GRANT CREATE DATABASE ON ACCOUNT TO ROLE COCO_HANDSON_ROLE;
GRANT CREATE INTEGRATION ON ACCOUNT TO ROLE COCO_HANDSON_ROLE;

-- Cortex Agent / Snowflake Intelligence の作成権限
GRANT CREATE SNOWFLAKE INTELLIGENCE ON ACCOUNT TO ROLE COCO_HANDSON_ROLE;

-- 現在のユーザーにロールを付与
SET current_user = (SELECT CURRENT_USER());
GRANT ROLE COCO_HANDSON_ROLE TO USER IDENTIFIER($current_user);

-- SNOWFLAKE.CORTEX_USER データベースロールを付与（Cortex AI機能に必要）
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE COCO_HANDSON_ROLE;

-- Cortex Search / Semantic View / Dynamic Table / Agent 作成に必要な権限
-- （DB作成後にスキーマレベルで付与するため、ここではACCOUNTレベルのみ）

-- ============================================
-- 2. Cortex クロスリージョン設定
-- ============================================
-- 日本リージョン等、米国以外からCortex AIを使用するために必要
ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION';

-- ============================================
-- 3. Git連携のAPI統合を作成
-- ============================================

CREATE OR REPLACE API INTEGRATION GIT_API_INTEGRATION_COCO
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/sfc-gh-kenokizono/')
  ENABLED = TRUE;

GRANT USAGE ON INTEGRATION GIT_API_INTEGRATION_COCO TO ROLE COCO_HANDSON_ROLE;

-- ============================================
-- 4. ハンズオン用ロールに切り替え
-- ============================================

USE ROLE COCO_HANDSON_ROLE;

-- データベース・スキーマ・ウェアハウスの作成
CREATE OR REPLACE DATABASE COCO_HANDSON_DB;
CREATE OR REPLACE SCHEMA RETAIL;
CREATE OR REPLACE WAREHOUSE COCO_HANDSON_WH WITH WAREHOUSE_SIZE = 'XSMALL';

USE DATABASE COCO_HANDSON_DB;
USE SCHEMA RETAIL;
USE WAREHOUSE COCO_HANDSON_WH;

-- ============================================
-- 5. Git リポジトリからデータをロード
-- ============================================

-- CSVファイルフォーマット
CREATE OR REPLACE FILE FORMAT HANDSON_CSV_FORMAT
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  TYPE = 'CSV';

-- Git リポジトリの接続
CREATE OR REPLACE GIT REPOSITORY GIT_COCO_HANDSON
  API_INTEGRATION = GIT_API_INTEGRATION_COCO
  ORIGIN = 'https://github.com/sfc-gh-kenokizono/coco-desktop-handson.git';

-- ステージの作成
CREATE OR REPLACE STAGE HANDSON_STAGE
  ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE')
  DIRECTORY = (ENABLE = TRUE)
  FILE_FORMAT = HANDSON_CSV_FORMAT;

-- Git からCSVファイルをコピー
COPY FILES INTO @HANDSON_STAGE
  FROM @GIT_COCO_HANDSON/branches/main/data/
  PATTERN = '.*\.csv$';

-- ============================================
-- 6. テーブル作成とデータロード（5テーブル）
-- ============================================

-- [1/5] PRODUCTS: 製品マスタ
CREATE OR REPLACE TABLE PRODUCTS (
  PRODUCT_ID NUMBER(38,0) PRIMARY KEY,
  PRODUCT_NAME VARCHAR(16777216),
  CATEGORY VARCHAR(16777216)
);
COPY INTO PRODUCTS FROM @HANDSON_STAGE/products.csv;

-- [2/5] SALES: 売上データ
CREATE OR REPLACE TABLE SALES (
  DATE DATE,
  REGION VARCHAR(16777216),
  PRODUCT_ID NUMBER(38,0),
  UNITS_SOLD NUMBER(38,0),
  SALES_AMOUNT NUMBER(38,2)
);
COPY INTO SALES FROM @HANDSON_STAGE/sales.csv;

-- [3/5] MARKETING_CAMPAIGN_METRICS: マーケティングキャンペーン指標
CREATE OR REPLACE TABLE MARKETING_CAMPAIGN_METRICS (
  DATE DATE,
  CATEGORY VARCHAR(16777216),
  CAMPAIGN_NAME VARCHAR(16777216),
  IMPRESSIONS NUMBER(38,0),
  CLICKS NUMBER(38,0)
);
COPY INTO MARKETING_CAMPAIGN_METRICS FROM @HANDSON_STAGE/marketing_campaign_metrics.csv;

-- [4/5] SOCIAL_MEDIA: ソーシャルメディア指標
CREATE OR REPLACE TABLE SOCIAL_MEDIA (
  DATE DATE,
  CATEGORY VARCHAR(16777216),
  PLATFORM VARCHAR(16777216),
  INFLUENCER VARCHAR(16777216),
  MENTIONS NUMBER(38,0)
);
COPY INTO SOCIAL_MEDIA FROM @HANDSON_STAGE/social_media_mentions.csv;

-- [5/5] SUPPORT_CASES: カスタマーサポートケース（日本語）
CREATE OR REPLACE TABLE SUPPORT_CASES (
  ID VARCHAR(16777216),
  TITLE VARCHAR(16777216),
  PRODUCT VARCHAR(16777216),
  TRANSCRIPT VARCHAR(16777216),
  DATE DATE
);
COPY INTO SUPPORT_CASES FROM @HANDSON_STAGE/support_case_ja.csv;

-- ============================================
-- 7. データ確認
-- ============================================

SELECT 'PRODUCTS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM PRODUCTS
UNION ALL
SELECT 'SALES', COUNT(*) FROM SALES
UNION ALL
SELECT 'MARKETING_CAMPAIGN_METRICS', COUNT(*) FROM MARKETING_CAMPAIGN_METRICS
UNION ALL
SELECT 'SOCIAL_MEDIA', COUNT(*) FROM SOCIAL_MEDIA
UNION ALL
SELECT 'SUPPORT_CASES', COUNT(*) FROM SUPPORT_CASES;

SELECT 'セットアップ完了！CoCo Desktop でハンズオンを開始してください。' AS STATUS;
