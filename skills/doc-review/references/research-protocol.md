# 最新情報リサーチ・プロトコル

## 原則

1. **一次情報のみを根拠とする。** 個人ブログ・まとめ記事・Q&Aサイトは手がかりにはなるが、指摘の根拠には使わない。
2. **確信があっても検索する。** モデル仕様・料金・規約・提供状況は学習知識のカットオフ後に変わっている可能性が常にある。「知っている」で済ませた項目が、そのままレビューの穴になる。
3. **確認できないものは断定しない。** 一次情報に到達できなかったクレームは「未確認」として報告し、確認方法を添える。

## 情報源の優先順位

1. ベンダー公式ドキュメント / APIリファレンス
2. 公式の利用規約・ポリシー原文(規約は必ず原文ページを web_fetch する)
3. 公式 changelog / リリースノート / 公式ブログ
4. 公式 GitHub リポジトリ(README・docs)
5. 信頼できる技術メディア(裏取りの補助のみ)

## 主要な一次情報源

- OpenAI: developers.openai.com / platform.openai.com/docs
- Google (Gemini): ai.google.dev(規約: ai.google.dev/gemini-api/terms)/ cloud.google.com/vertex-ai
- Anthropic: docs.claude.com
- AWS: docs.aws.amazon.com(制約値は各サービスの quotas ページ)
- Google Cloud: cloud.google.com/docs
- Azure: learn.microsoft.com

## 検索の型

- デフォルト値: `<モデル名> <パラメータ名> default` + 公式ドメイン指定(allowed_domains)
- 規約・年齢制限: 規約ページを直接 fetch して該当条文を引用する(検索結果の要約を根拠にしない)
- 制約値: `<サービス名> quotas limits` で公式quotasページへ
- 廃止予定: `<サービス名> deprecation end of life`
- 料金: 公式 pricing ページの現行値と文書記載値を比較

## 検証結果の記録

クレームごとに以下を記録してから報告に進む:

- 検証結果: 一致 / 不一致 / 未確認
- 根拠URL(一次情報)
- 不一致の場合: 文書の記載値 vs 一次情報の現行値
- 文書の作成日時点では正しかった可能性(仕様変更日が特定できる場合は注記)

## 鮮度の扱い

文書に日付がある場合、「執筆時点では正しかったが現在は変わっている」ケースを区別して報告する。これは執筆者の誤りではなく更新漏れであり、指摘のトーンが変わる。
