# CoCo Desktop ハンズオン 進行ガイド

このファイルは、ハンズオン中に CoCo Desktop に入力する指示文をまとめたものです。
各 Step の指示をコピー＆ペースト、またはアレンジして使ってください。

---

## Step 1: データ探索（20分）

### 1-1. テーブルの概要を把握する

```
#SALES このテーブルの概要を教えてください。データのサンプルも5件見せてください。
```

### 1-2. スキーマ全体を把握する

```
RETAIL スキーマ内の全テーブルの構造と関係を説明してください。
```

### 1-3. 自然言語で分析クエリを生成する

```
商品カテゴリ別の売上金額TOP5を出してください。
```

### 1-4. 文脈を活かした追加指示

```
月別に推移を見せてください。折れ線グラフで可視化して。
```

### 1-5. データ品質の確認

```
各テーブルのNULL件数や重複の有無を確認してください。
データ構造の問題点があれば指摘してください。
```

---

## Step 2: Dynamic Table でパイプライン構築（20分）

### 2-1. Dynamic Table の計画を立てる

```
SALES テーブルと PRODUCTS テーブルを結合して、
月別・カテゴリ別の売上集計マートを Dynamic Table として作成したいです。

テーブル名: MART_MONTHLY_SALES
含める列: 年月、カテゴリ、商品数、総販売数量、総売上金額
TARGET_LAG: 1 day

まず計画を見せてください。
```

### 2-2. 実行する

```
計画通りに作成してください。
```

### 2-3. 結果を確認する

```
作成された MART_MONTHLY_SALES の件数と内容を確認してください。
```

---

## Step 3: Semantic View の作成（20分）

### 3-1. Semantic View を作成する

```
RETAIL スキーマのテーブル群（SALES, PRODUCTS, MARKETING_CAMPAIGN_METRICS, SOCIAL_MEDIA）を使って、
売上・マーケティング分析用の Semantic View を作成してください。

要件:
- ビュー名: RETAIL_ANALYTICS_SV
- 日本語シノニムを各テーブル・ディメンション・メトリクスに設定
- SALES と PRODUCTS は PRODUCT_ID で結合
- メトリクス: 総売上金額、総販売数量、平均売上金額、CTR（クリック率）、総メンション数
- ディメンション: 日付、地域、カテゴリ、商品名、キャンペーン名、プラットフォーム、インフルエンサー
```

### 3-2. 検証する

```
作成した Semantic View を reflect して、問題がないか確認してください。
問題があれば修正してください。
```

### 3-3. テスト質問を投げる

```
作成した Semantic View に対して、以下の質問でテストしてください:
「製品カテゴリ別の総売上金額を教えて」
```

---

## Step 4: Cortex Agent の作成（15分）

### 4-1. Cortex Search Service を作成する

```
SUPPORT_CASES テーブルを使って Cortex Search Service を作成してください。

設定:
- サービス名: SUPPORT_CASES_SEARCH
- 検索対象列: TRANSCRIPT
- 表示列: TITLE, PRODUCT, DATE
- ウェアハウス: COCO_HANDSON_WH
```

### 4-2. Cortex Agent を作成する

```
以下のツールを組み合わせた Cortex Agent を作成してください。

エージェント名: RETAIL_AI_AGENT
ツール:
  1. Cortex Analyst: Step 3で作成した RETAIL_ANALYTICS_SV
  2. Cortex Search: Step 4-1で作成した SUPPORT_CASES_SEARCH

説明: 売上・マーケティングデータの分析と、カスタマーサポートケースの検索を統合したAIエージェント

オーケストレーション指示:
- グラフを使用して視覚的に回答できる場合は、常にグラフを生成する
- 日本語で回答する
```

---

## Step 5: Streamlit ダッシュボード生成（15分）

### 5-1. Streamlit コードを生成する

```
MART_MONTHLY_SALES（Dynamic Table）を使った売上ダッシュボードの
Streamlit コードを生成してください。

要件:
- サイドバーにカテゴリフィルター
- KPIカード: 総売上金額、総販売数量、商品数
- 月別売上推移の折れ線グラフ
- カテゴリ別売上の棒グラフ
- Snowflake接続は st.connection("snowflake") を使用
- 日本語のタイトルとラベル
```

### 5-2. Snowsight で Streamlit を作成

**（この手順は Snowsight のブラウザ上で実施）**

1. Snowsight にログイン（ロール: `COCO_HANDSON_ROLE` を選択）
2. 左メニュー「Projects」→「Streamlit」→「+ Streamlit App」
3. App name: `RETAIL_DASHBOARD`
4. Warehouse: `COCO_HANDSON_WH`
5. Database/Schema: `COCO_HANDSON_DB` / `RETAIL`
6. エディタに CoCo が生成したコードを貼り付け
7. 「Run」で動作確認

### 5-3. カスタマイズ（時間があれば）

```
ダッシュボードに地域別の売上ヒートマップを追加してください。
コードを更新してください。
```

---

## Step 6: CoWork で Agent と対話（10分）

**（この手順は Snowsight のブラウザ上で実施）**

### Snowsight での操作手順

1. Snowsight → 左メニュー「AI と ML」→「Cortex Agents」
2. `RETAIL_AI_AGENT` を選択
3. 以下の質問を投げてみてください:

### 質問例

```
6月から8月までの製品カテゴリ別の売上動向を教えてください
```

```
最近のサポートケースでジャケットに関してどのような問題が報告されていますか？
```

```
売上が最も高いカテゴリの、ソーシャルメディアでのメンション推移を教えてください
```

---

## 完了！

おめでとうございます。このハンズオンで以下を体験しました:

1. **データ探索**: CoCo による自然言語 SQL 生成と文脈保持
2. **パイプライン構築**: Dynamic Table の計画と作成
3. **AI基盤構築**: Semantic View による意味的データモデル定義
4. **エージェント構築**: Cortex Agent で構造化 + 非構造化データを統合
5. **アプリ開発**: CoCo によるStreamlitコード生成 → Snowsight でデプロイ
6. **業務活用**: CoWork (Snowflake Intelligence) での自然言語分析
