#!/bin/bash
# Cost Explorer APIから実額コストを取得する（$0.01/リクエスト × 3回/プロファイル）
# 使い方: costs.sh <出力ディレクトリ> [プロファイル ...]（省略時はcost-report）
# 認証: ~/.aws/credentials のプロファイル（cost-report = 読み取り専用IAM）
# 制限: CEのNextPageToken（ページネーション）は未対応。月次×サービス別程度の粒度では発生しない
set -u

OUT_DIR="${1:?出力ディレクトリを指定してください}"
shift
PROFILES=("${@:-cost-report}")

command -v aws >/dev/null || { echo "ERROR: aws CLIが見つかりません" >&2; exit 1; }
command -v jq  >/dev/null || { echo "ERROR: jqが見つかりません" >&2; exit 1; }

mkdir -p "$OUT_DIR"
ERR="$OUT_DIR/aws_errors.log"
ACCOUNTS="$OUT_DIR/aws_accounts.txt"
: > "$ERR"
: > "$ACCOUNTS"   # 再実行時の重複を防ぐため毎回初期化
FAILED=0

START_3M=$(date -v-3m +%Y-%m-01 2>/dev/null || date -d "3 months ago" +%Y-%m-01)  # macOS/Linux両対応
TODAY=$(date +%Y-%m-%d)
MONTH_START=$(date +%Y-%m-01)

# CE呼び出しの共通処理: 実行 → レスポンスの中身まで検証 → 成否を表示
fetch_ce() {
  local prof="$1" outfile="$2"; shift 2
  if aws --profile "$prof" ce get-cost-and-usage "$@" --output json > "$outfile" 2>>"$ERR" \
     && jq -e '.ResultsByTime | length > 0' "$outfile" >/dev/null 2>>"$ERR"; then
    echo "OK  ${outfile##*/}"
  else
    echo "NG  ${outfile##*/}  → 詳細は $ERR"
    FAILED=1
  fi
}

for prof in "${PROFILES[@]}"; do
  id=$(aws --profile "$prof" sts get-caller-identity --query Account --output text 2>>"$ERR")
  if [ -z "${id:-}" ]; then
    echo "$prof BROKEN" >> "$ACCOUNTS"
    echo "NG  プロファイル ${prof} の認証に失敗 → 詳細は $ERR"
    FAILED=1
    continue
  fi
  echo "$prof $id OK" >> "$ACCOUNTS"

  # 月次×サービス別（直近3ヶ月）
  fetch_ce "$prof" "$OUT_DIR/cost_monthly_service_$prof.json" \
    --time-period "Start=$START_3M,End=$TODAY" \
    --granularity MONTHLY --metrics UnblendedCost \
    --group-by Type=DIMENSION,Key=SERVICE

  # 日次合計（今月・急増検知用）
  fetch_ce "$prof" "$OUT_DIR/cost_daily_$prof.json" \
    --time-period "Start=$MONTH_START,End=$TODAY" \
    --granularity DAILY --metrics UnblendedCost

  # 連結アカウント別（Organizations利用時のみ意味を持つ）
  fetch_ce "$prof" "$OUT_DIR/cost_monthly_account_$prof.json" \
    --time-period "Start=$START_3M,End=$TODAY" \
    --granularity MONTHLY --metrics UnblendedCost \
    --group-by Type=DIMENSION,Key=LINKED_ACCOUNT
done

if [ "$FAILED" -eq 0 ]; then
  echo "COSTS DONE"
else
  echo "COSTS DONE (一部失敗あり — aws_errors.log を確認)"
  exit 1
fi
