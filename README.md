# CoCo Desktop ハンズオン

Cortex Code Desktop を使ったデータ分析・パイプライン構築・アプリ開発のハンズオンです。

## 所要時間

2時間（質疑応答含む）

## 体験する内容

| Step | 内容 | 所要時間 |
|------|------|----------|
| 1 | データ探索 + 自然言語 SQL 生成 | 20分 |
| 2 | Dynamic Table でデータパイプライン構築 | 20分 |
| 3 | Semantic View の作成 | 20分 |
| 4 | Cortex Agent の作成 | 15分 |
| 5 | Streamlit ダッシュボード生成 | 15分 |
| 6 | CoWork (Snowflake Intelligence) で対話 | 10分 |

## 前提条件

### 参加者 PC

| 項目 | 要件 |
|------|------|
| OS | macOS 12+ / Windows 10 (64bit)+ |
| アプリ | CoCo Desktop インストール済み |
| ブラウザ | Chrome 推奨（Snowsight 用） |
| ネットワーク | `*.snowflakecomputing.com` に HTTPS (443) アクセス可能 |
| その他 | Snow CLI / Python / Node.js は不要 |

### Snowflake アカウント

| 項目 | 要件 |
|------|------|
| エディション | Enterprise 以上（トライアル可） |
| クラウド/リージョン | AWS 推奨 |
| 事前実行 | `sql/setup.sql` を ACCOUNTADMIN で実行済み |

### setup.sql が設定する内容

- ロール: `COCO_HANDSON_ROLE`（必要な権限付き）
- データベース: `COCO_HANDSON_DB`
- スキーマ: `RETAIL`
- ウェアハウス: `COCO_HANDSON_WH` (X-Small)
- テーブル: 5テーブル（売上、商品、マーケティング、SNS、サポートケース）
- `CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION'`
- `SNOWFLAKE.CORTEX_USER` データベースロール付与

## 事前確認チェックリスト

参加者に事前に確認する項目:

- [ ] CoCo Desktop をインストールできるか（MDM 制限の有無）
- [ ] `*.snowflakecomputing.com` に HTTPS 接続できるか（Proxy/FW）
- [ ] Snowflake アカウントの URL と認証方式（パスワード / SSO）
- [ ] ACCOUNTADMIN で事前 SQL を実行できる人がいるか

## ハンズオンの進め方

1. **事前準備**: Snowsight で `sql/setup.sql` を実行
2. **CoCo Desktop 起動**: このフォルダをワークスペースとして開く
3. **ハンズオン実施**: `prompt.md` の指示に沿って進行
4. **終了後**: `sql/cleanup.sql` でリソースを削除

## フォルダ構成

```
coco-desktop-handson/
├── README.md          # このファイル
├── AGENTS.md          # CoCo のプロジェクトルール
├── prompt.md          # ハンズオン進行ガイド（CoCo への指示集）
├── sql/
│   ├── setup.sql      # 事前セットアップ SQL
│   └── cleanup.sql    # リソース削除 SQL
└── data/
    ├── products.csv
    ├── sales.csv
    ├── marketing_campaign_metrics.csv
    ├── social_media_mentions.csv
    └── support_case_ja.csv
```

## ブロッカーになりやすい問題

| 問題 | 対処法 |
|------|--------|
| MDM で CoCo Desktop インストール不可 | IT部門への事前申請（1-2週間前） |
| Proxy/FW で Snowflake 接続不可 | テザリング等の代替案を案内 |
| CORTEX_ENABLED_CROSS_REGION 未設定 | ACCOUNTADMIN 権限を持つ方に同席依頼 |
| SSL 復号 (MITM Proxy) | 証明書エラーが出る場合はProxy除外設定 |
