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
├── SECURITY.md
├── CONTRIBUTING.md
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

## ライセンス

[MIT](LICENSE) — Copyright (c) 2026 Solvio, Inc.
