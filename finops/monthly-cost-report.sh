#!/usr/bin/env bash
set -euo pipefail

PROFILE="${AWS_PROFILE:-infra26a-management}"
REGION="us-east-1"

START_DATE="${1:?Provide start date}"
END_DATE="${2:?Provide end date}"

OUTPUT_DIR="$HOME/Downloads/finops-reports"
mkdir -p "$OUTPUT_DIR"

JSON_FILE="$OUTPUT_DIR/aws-cost-${START_DATE}-to-${END_DATE}.json"

aws ce get-cost-and-usage \
  --profile "$PROFILE" \
  --region "$REGION" \
  --time-period "Start=$START_DATE,End=$END_DATE" \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=LINKED_ACCOUNT Type=DIMENSION,Key=SERVICE \
  --filter '{"Dimensions":{"Key":"LINKED_ACCOUNT","Values":["740869215034","593278572747","865359941901"]}}' \
  --output json \
  --no-cli-pager > "$JSON_FILE"

echo "Report generated successfully: $JSON_FILE"