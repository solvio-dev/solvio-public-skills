#!/bin/bash
# 削減余地のスキャン: 未使用EIP・未接続EBS・停止中インスタンス・ライトサイジング推奨
# 使い方: waste_scan.sh <出力ディレクトリ> [プロファイル ...]（省略時はcost-report）
# リージョンは有効リージョン全件を走査
set -u
OUT_DIR="${1:?出力ディレクトリを指定してください}"
shift
PROFILES=("${@:-cost-report}")
mkdir -p "$OUT_DIR"
ERR="$OUT_DIR/aws_errors.log"
OUT="$OUT_DIR/waste.jsonl"
: > "$OUT"

AWSBIN=$(command -v aws || echo /opt/homebrew/bin/aws)
awscmd() { "$AWSBIN" "$@" 2>>"$ERR"; }

for prof in "${PROFILES[@]}"; do
  export AWS_PROFILE="$prof"

  # 有効リージョンの列挙（opt-inでないもの）
  regions=$(awscmd ec2 describe-regions --query "Regions[?OptInStatus!='not-opted-in'].RegionName" --output text 2>/dev/null)
  [ -z "$regions" ] && regions="ap-northeast-1"

  for r in $regions; do
    # 未関連付けElastic IP（無条件で課金される）
    awscmd ec2 describe-addresses --region "$r" \
      --query "Addresses[?AssociationId==null].[PublicIp,AllocationId]" --output json \
      | jq -c --arg p "$prof" --arg r "$r" '.[] | {profile:$p, region:$r, type:"idle_eip", ip:.[0], allocationId:.[1]}' >> "$OUT"

    # 未接続EBSボリューム
    awscmd ec2 describe-volumes --region "$r" \
      --filters Name=status,Values=available \
      --query "Volumes[].[VolumeId,Size,VolumeType]" --output json \
      | jq -c --arg p "$prof" --arg r "$r" '.[] | {profile:$p, region:$r, type:"unattached_ebs", volumeId:.[0], sizeGb:.[1], volumeType:.[2]}' >> "$OUT"

    # 停止中インスタンス（EBS・EIP課金は継続）
    awscmd ec2 describe-instances --region "$r" \
      --filters Name=instance-state-name,Values=stopped \
      --query "Reservations[].Instances[].[InstanceId,InstanceType,LaunchTime]" --output json \
      | jq -c --arg p "$prof" --arg r "$r" '.[] | {profile:$p, region:$r, type:"stopped_instance", instanceId:.[0], instanceType:.[1], launchTime:.[2]}' >> "$OUT"

    # 実行中インスタンス（常時稼働の棚卸し）
    awscmd ec2 describe-instances --region "$r" \
      --filters Name=instance-state-name,Values=running \
      --query "Reservations[].Instances[].[InstanceId,InstanceType,LaunchTime]" --output json \
      | jq -c --arg p "$prof" --arg r "$r" '.[] | {profile:$p, region:$r, type:"running_instance", instanceId:.[0], instanceType:.[1], launchTime:.[2]}' >> "$OUT"

    # RDSインスタンス
    awscmd rds describe-db-instances --region "$r" \
      --query "DBInstances[].[DBInstanceIdentifier,DBInstanceClass,DBInstanceStatus]" --output json \
      | jq -c --arg p "$prof" --arg r "$r" '.[] | {profile:$p, region:$r, type:"rds", id:.[0], class:.[1], status:.[2]}' >> "$OUT"
  done

  # ライトサイジング推奨（Cost Explorer・グローバル）
  awscmd ce get-rightsizing-recommendation --service AmazonEC2 --output json 2>/dev/null \
    | jq -c --arg p "$prof" '.RightsizingRecommendations[]? | {profile:$p, type:"rightsizing",
        instance:.CurrentInstance.ResourceId,
        action:.RightsizingType,
        savingsUSD:(.TerminateRecommendationDetail.EstimatedMonthlySavings // .ModifyRecommendationDetail.TargetInstances[0].EstimatedMonthlySavings)}' >> "$OUT"
done
echo "WASTE SCAN DONE: $(wc -l < "$OUT") 件"
