# solvio-public-skills

[Solvio株式会社](https://solvio.co.jp/) が公開する [Claude Code](https://code.claude.com/) 用スキル集です。実際の業務・案件で使っているスキルを汎用化して公開しています。

## スキル一覧

| スキル | 概要 |
|---|---|
| [aws-cost-report](skills/aws-cost-report/) | AWSの利用金額と利用状況を集計し、削減案つきレポートを生成。「AIは読み取りのみ、実行は人間」を読み取り専用IAMで物理的に保証する安全設計 |
| [doc-review](skills/doc-review/) | 事実誤認・技術的誤り・規約違反リスク・内部矛盾を検出する網羅的ドキュメントレビュー。一次情報との突合とOpenAI Codexによる独立クロスレビューで盲点を補正 |

## インストール

使いたいスキルを Claude Code のスキルディレクトリにコピーします。

```bash
git clone https://github.com/solvio-dev/solvio-public-skills.git
cp -r solvio-public-skills/skills/<skill-name> ~/.claude/skills/
```

プロジェクト単位で使う場合は `<project>/.claude/skills/<skill-name>` に配置します。セットアップの詳細・必要環境は各スキルの README を参照してください。

## リポジトリ構成

```
solvio-public-skills/
├── README.md
├── LICENSE
└── skills/
    ├── aws-cost-report/
    │   ├── SKILL.md
    │   ├── README.md
    │   └── scripts/
    └── doc-review/
        ├── SKILL.md
        ├── README.md
        ├── references/
        └── scripts/
```

## メンテナンス方針

このリポジトリは Solvio のメンバーがメンテナンスしています。**外部からの Pull Request は受け付けていません**（マージされません）。不具合の報告や機密情報の混入の指摘は Issue でお知らせください。

各スキルのセキュリティ上の注意（外部サービスへのデータ送信、AWS権限の分離設計など）は、各スキルの README に記載しています。

## 免責事項

各スキルは実際の業務で使用しているものを汎用化して公開していますが、無保証で提供されます。特に aws-cost-report のセットアップや doc-review の外部サービス送信については、必ずご自身の環境・組織のポリシーで検証のうえ利用してください。

## ライセンス

[MIT](LICENSE) — Copyright (c) 2026 Solvio, Inc.
