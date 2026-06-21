# Project Rules

## Snowflake Environment

- Database: `COCO_HANDSON_DB`
- Schema: `RETAIL`
- Warehouse: `COCO_HANDSON_WH`
- Role: `COCO_HANDSON_ROLE`

## Language

- Always respond in Japanese.
- SQL comments should be in Japanese.
- When creating Snowflake objects (Semantic View, Agent, etc.), descriptions and synonyms should be in Japanese.

## Safety Rules

- Never execute DROP or DELETE statements without explicit user permission.
- Never modify or truncate existing tables.
- Always confirm before executing DDL that creates objects with costs (e.g., warehouses, Cortex Search Services).

## SQL Style

- Use uppercase for SQL keywords (SELECT, FROM, WHERE, etc.)
- Use uppercase for Snowflake object names
- Include comments explaining each major step

## Available Tables

| Table | Description |
|-------|-------------|
| PRODUCTS | 製品マスタ (product_id, product_name, category) |
| SALES | 売上取引データ (date, region, product_id, units_sold, sales_amount) |
| MARKETING_CAMPAIGN_METRICS | マーケティングキャンペーン指標 (date, category, campaign_name, impressions, clicks) |
| SOCIAL_MEDIA | ソーシャルメディアメンション (date, category, platform, influencer, mentions) |
| SUPPORT_CASES | カスタマーサポート会話記録・日本語 (id, title, product, transcript, date) |
