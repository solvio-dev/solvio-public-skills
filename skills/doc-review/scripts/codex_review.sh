#!/usr/bin/env bash
# codex_review.sh — Codex CLI による独立ドキュメントレビュー
# Usage: bash codex_review.sh <document-file> <output-file>
# Exit codes: 0=成功 / 2=引数エラー / 3=codex未インストール / 4=実行失敗
set -euo pipefail

DOC="${1:-}"
OUT="${2:-}"

if [[ -z "$DOC" || -z "$OUT" ]]; then
  echo "Usage: bash codex_review.sh <document-file> <output-file>" >&2
  exit 2
fi
if [[ ! -f "$DOC" ]]; then
  echo "ERROR: document not found: $DOC" >&2
  exit 2
fi
OUT_DIR="$(dirname "$OUT")"
if [[ "$OUT_DIR" != "." && ! -d "$OUT_DIR" ]]; then
  echo "ERROR: output directory not found: $OUT_DIR" >&2
  exit 2
fi
MAX_BYTES="${MAX_BYTES:-200000}"
DOC_BYTES="$(wc -c < "$DOC" | tr -d ' ')"
if (( DOC_BYTES > MAX_BYTES )); then
  echo "ERROR: document too large for inline Codex prompt: ${DOC_BYTES} bytes (limit: ${MAX_BYTES})" >&2
  exit 2
fi
if ! command -v codex >/dev/null 2>&1; then
  echo "CODEX_NOT_AVAILABLE: codex CLI が見つかりません。インストールは行わず、クロスレビューは実施不可として報告してください(references/codex-integration.md 参照)。" >&2
  exit 3
fi

PROMPT="あなたは独立したドキュメントレビュアーです。以下のドキュメントをレビューし、次の観点で誤りの可能性がある箇所をすべて列挙してください。

1. 事実誤認の疑い(技術仕様、モデル/APIのパラメータ・デフォルト値、サービスの提供条件・利用規約・年齢制限)
2. 数値・計算の誤り(合計、比率、件数の不整合)
3. 日付・曜日・祝日の誤り
4. 文書内の矛盾(定義の揺れ、前提と結論の不一致、評価基準の破綻)
5. サービス選定・アーキテクチャの妥当性への疑問
6. 誤字・表記ゆれ・生タグ残存

各指摘は「該当箇所の引用 / 何が問題か / 確認方法」の3点で出力してください。確信が持てないものも「要確認」として必ず挙げてください。

=== ドキュメントここから ===
$(cat "$DOC")
=== ドキュメントここまで ==="

# codex exec: 非対話モード。最終メッセージのみ stdout に出る。
# --skip-git-repo-check: git リポジトリ外でも実行可能にする。
if codex exec --skip-git-repo-check "$PROMPT" > "$OUT" 2>/dev/null; then
  if [[ -s "$OUT" ]]; then
    echo "OK: Codexレビュー結果を $OUT に保存しました。"
    exit 0
  fi
  echo "ERROR: codex の出力が空です。" >&2
  exit 4
else
  echo "ERROR: codex exec の実行に失敗しました。認証状態 (codex login / CODEX_API_KEY) を確認してください。" >&2
  exit 4
fi
