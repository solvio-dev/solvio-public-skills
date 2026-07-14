# doc-review

事実誤認・技術的誤り・規約違反リスク・内部矛盾を検出する、Claude Code 用の網羅的ドキュメントレビュースキルです。

資料・企画書・提案書・報告書・議事録などのドキュメントを、以下の三本柱でレビューします。

1. **最新の一次情報との突合** — モデル仕様・料金・利用規約などの検証可能なクレームを抽出し、WebSearch でベンダー公式ドキュメント・規約原文に突き合わせる
2. **独立レビュアーとのクロスチェック** — OpenAI Codex CLI に同じ文書を独立レビューさせ、指摘を突合する（同一モデル系だけのレビューは同じ盲点を共有するため）
3. **機械的な内部整合検証** — 数値の検算・日付の曜日検証を bash で実行し、用語の揺れ・前提と結論の矛盾を全出現箇所で突き合わせる

## インストール

```bash
git clone https://github.com/solvio-dev/solvio-public-skills.git
cp -r solvio-public-skills/skills/doc-review ~/.claude/skills/
```

Claude Code のセッションで「ファクトチェックして」「この資料をレビューして」などと依頼するか、`/doc-review` で明示的に起動します。

## 使用例

```text
docs/proposal.md をファクトチェックして
```

```text
このNotionページをdoc-reviewでレビューして: https://notion.so/...
```

Codex クロスレビューを使う場合は、事前に Codex CLI をインストールして認証しておきます。

```bash
npm install -g @openai/codex
codex login
```

## 必要環境

| 依存 | 必須/任意 | 用途 |
|---|---|---|
| Claude Code | 必須 | スキルの実行環境 |
| [OpenAI Codex CLI](https://developers.openai.com/codex/cli/features) | 任意 | 独立クロスレビュー（Phase 5）。未インストールの場合、クロスレビューは実施されず、その旨が報告に明記される（自動インストールは行わない） |
| Notion MCP | 任意 | Notionページのレビュー時のみ |
| Google Drive MCP | 任意 | Google Docs/Sheets のレビュー時のみ |
| docx/pdf/pptx/xlsx スキル | 任意 | ローカルのOffice/PDFファイルのレビュー時のみ |

## ディレクトリ構成

```
doc-review/
├── SKILL.md                        # ワークフロー本体(Phase 0〜6)
├── references/
│   ├── claim-checklist.md          # 検証可能クレームの抽出チェックリスト
│   ├── research-protocol.md        # 一次情報リサーチの手順
│   └── codex-integration.md        # Codexクロスレビュー連携の詳細
└── scripts/
    └── codex_review.sh             # Codex CLI 非対話実行スクリプト
```

## ⚠️ 機密文書の取り扱いについて（必読）

このスキルは、レビュー対象文書の**全文を外部サービスに送信**します。

- **OpenAI (Codex CLI)**: Phase 5 のクロスレビューで文書全文がプロンプトとして送信されます。データの取り扱いは、利用者の Codex CLI の認証方法（ChatGPT アカウント / API キー）に応じた OpenAI の規約・データポリシーに従います
- **Web検索**: Phase 3 のリサーチで、文書内のクレーム（製品名・数値等）が検索クエリに含まれる場合があります

機密情報・個人情報を含む文書に使用する場合は、所属組織のポリシーと各サービスの規約を事前に確認してください。Codex への送信を避けたい場合は、Codex CLI をインストールしない環境で実行すれば Phase 5 はスキップされます。

CI 等で `CODEX_API_KEY` を使う場合は、ジョブ全体の環境変数に設定せず、スクリプトを呼び出す単一コマンドにだけインラインで渡してください（[公式のセキュリティ推奨](https://developers.openai.com/codex/noninteractive)）。

```bash
CODEX_API_KEY=<api-key> bash scripts/codex_review.sh review-target.md codex-findings.md
```

## レポート形式

重要度順（Critical / High / Medium / Low + 未確認事項）で報告し、**検証して問題なかった点も必ず記載**します（レビューの網羅性の証明）。すべての指摘には一次情報URLまたは文書内該当箇所の根拠が付きます。

## ライセンス

[MIT](../../LICENSE)
