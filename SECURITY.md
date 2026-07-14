# Security Policy

## 各スキルのセキュリティ設計・注意事項

- **aws-cost-report**: AIの権限を読み取り専用IAMユーザーに制限する設計です。セットアップ手順どおり、読み取り専用プロファイルのみをAIに使わせてください
- **doc-review**: レビュー対象文書の内容を外部サービス（OpenAI Codex CLI、Web検索）に送信する場合があります。機密情報・個人情報を含む文書に使う前に、所属組織のポリシーと利用サービスの規約を確認してください

詳細は各スキルの README を参照してください。

## 脆弱性の報告

脆弱性や機密情報の混入を見つけた場合は、公開Issueではなく [GitHub Security Advisories](../../security/advisories/new) から非公開で報告してください。
