# aws-cost-report — Claude Code Skill

AWSの利用金額（Cost Explorer実額）と利用状況を集計し、削減案つきのMarkdownレポートを生成する [Claude Code](https://code.claude.com/) 用スキルです。

## 特徴: 「AIは読み取りのみ、実行は人間」の安全設計

このスキルの核心は、AIの権限を**読み取り専用IAMユーザーに物理的に制限する**設計です。

- AIが使えるのは読み取り専用プロファイル `cost-report` のみ（Cost Explorer / Describe / List）
- リソースの削除・停止・変更は、AIが**実行用スクリプトを生成して人間に実行を依頼**する
- AIの誤操作やプロンプトインジェクションが実害にならない構造を、運用ルールではなく**IAM権限で保証**
- 人間の実行後は、AIが読み取り権限で結果を検証（即時のDescribe確認 + 翌日以降のCost Explorer日次確認)

レポートには以下が含まれます:

- 月次×サービス別・連結アカウント別の実額推移（直近3ヶ月+当月）
- 日次コストによる急増検知
- 削減余地スキャン（未使用EIP / 未接続EBS / 停止中・常時稼働インスタンス / RDS / ライトサイジング推奨）
- 前回レポートとの差分・繰り越し事項の追跡

## 前提

- [aws CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) / [jq](https://jqlang.github.io/jq/)
- Claude Code
- macOS / Linux（スクリプトは両対応）

## セットアップ

### 1. 読み取り専用IAMユーザーの作成（AWS側・初回のみ）

**管理者権限のプロファイル**で以下を順に実行します（管理者プロファイルが `default` 以外の場合は各コマンドに `--profile <管理者プロファイル>` を付けてください）。

#### 1-1. IAMユーザーの作成

```bash
aws iam create-user --user-name cost-report-readonly
```

期待される出力:

```json
{
    "User": {
        "Path": "/",
        "UserName": "cost-report-readonly",
        "UserId": "AIDAXXXXXXXXXXXXXXXXX",
        "Arn": "arn:aws:iam::123456789012:user/cost-report-readonly",
        "CreateDate": "2026-07-09T05:00:00+00:00"
    }
}
```

#### 1-2. 読み取り専用ポリシーの付与（インライン）

```bash
aws iam put-user-policy \
  --user-name cost-report-readonly \
  --policy-name CostReportReadOnly \
  --policy-document '{
    "Version": "2012-10-17",
    "Statement": [
      {
        "Sid": "CostReportReadOnly",
        "Effect": "Allow",
        "Action": [
          "ce:GetCostAndUsage",
          "ce:GetRightsizingRecommendation",
          "ec2:DescribeRegions",
          "ec2:DescribeAddresses",
          "ec2:DescribeVolumes",
          "ec2:DescribeInstances",
          "rds:DescribeDBInstances"
        ],
        "Resource": "*"
      }
    ]
  }'
```

期待される出力: **なし**（何も表示されなければ成功）。付与結果は次のコマンドで確認できます:

```bash
aws iam list-user-policies --user-name cost-report-readonly
```

```json
{
    "PolicyNames": [
        "CostReportReadOnly"
    ]
}
```

#### 1-3. アクセスキーの発行

```bash
aws iam create-access-key --user-name cost-report-readonly
```

期待される出力:

```json
{
    "AccessKey": {
        "UserName": "cost-report-readonly",
        "AccessKeyId": "AKIAIOSFODNN7EXAMPLE",
        "Status": "Active",
        "SecretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "CreateDate": "2026-07-09T05:01:00+00:00"
    }
}
```

> ⚠️ `SecretAccessKey` は**この出力でしか確認できません**。次のステップですぐプロファイルに設定してください。

#### 1-4. プロファイル `cost-report` の設定

上の出力の `AccessKeyId` と `SecretAccessKey` を使って設定します:

```bash
aws configure set aws_access_key_id     "AKIAIOSFODNN7EXAMPLE" --profile cost-report
aws configure set aws_secret_access_key "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY" --profile cost-report
aws configure set region ap-northeast-1 --profile cost-report
```

期待される出力: なし（`~/.aws/credentials` に `[cost-report]` セクションが作成されます）。

#### 1-5. 動作確認

```bash
aws sts get-caller-identity --profile cost-report
```

期待される出力（`Arn` が `user/cost-report-readonly` になっていればOK）:

```json
{
    "UserId": "AIDAXXXXXXXXXXXXXXXXX",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/cost-report-readonly"
}
```

### 2. スキルのインストール（端末ごと）

```bash
git clone https://github.com/solvio-dev/solvio-public-skills.git
cp -r solvio-public-skills/skills/aws-cost-report ~/.claude/skills/
```

プロジェクト単位で使う場合は `<project>/.claude/skills/aws-cost-report` に配置します。

## 使い方

Claude Code で以下のように依頼するとスキルが起動します:

```
/aws-cost-report
```

または「AWSコストを確認して」「AWSの請求を見て削減案を出して」など。

レポートは `~/aws-cost-reports/YYYY-MM-DD.md` に保存され、実行のたびに前回レポートとの差分が報告されます。削減アクションが必要な場合は、AIが `~/aws-cost-reports/pending/` に実行用スクリプトを生成するので、内容を確認のうえ自分のターミナルで実行してください。

## 料金

Cost Explorer APIは $0.01/リクエストです（1回のレポート生成で数円程度。レポート脚注にも記載されます）。

## 構成

```
aws-cost-report/
├── SKILL.md              # スキル本体（Claudeへの指示）
└── scripts/
    ├── costs.sh          # Cost Explorer実額取得（月次×サービス/日次/アカウント別）
    └── waste_scan.sh     # 削減余地スキャン（EIP/EBS/EC2/RDS/ライトサイジング）
```

## ライセンス

[MIT](../../LICENSE)
