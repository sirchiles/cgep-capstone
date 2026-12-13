#!/usr/bin/env bash
# GAP-03 | SOC 2 CC6.7: Detection tests.

set -euo pipefail

BUCKET=$(terraform -chdir=terraform output -raw uploads_bucket)

PATTERN=$(aws events describe-rule \
  --name acme-health-intake-uploads-policy-deleted \
  --region us-east-1 \
  --query EventPattern \
  --output text)

test_event() {
  local name="$1"
  local bucket="$2"
  local expected="$3"
  local error="${4:-}"
  local event result

  event=$(cat <<EOF
{
  "version": "0",
  "id": "11111111-1111-1111-1111-111111111111",
  "source": "aws.s3",
  "detail-type": "AWS API Call via CloudTrail",
  "account": "123456789012",
  "region": "us-east-1",
  "time": "2026-01-01T00:00:00Z",
  "resources": [],
  "detail": {
    "eventSource": "s3.amazonaws.com",
    "eventName": "DeleteBucketPolicy",
    "requestParameters": {
      "bucketName": "$bucket"
    }
    $error
  }
}
EOF
)

  result=$(aws events test-event-pattern \
    --region us-east-1 \
    --event-pattern "$PATTERN" \
    --event "$event" \
    --query Result \
    --output text)

  if [[ "$result" != "$expected" ]]; then
    echo "FAIL: $name (expected $expected, got $result)"
    exit 1
  fi

  echo "PASS: $name"
}

test_event "Successful uploads policy deletion" \
  "$BUCKET" True

test_event "Failed uploads policy deletion" \
  "$BUCKET" False ', "errorCode": "AccessDenied"'

test_event "Unrelated bucket policy deletion" \
  "synthetic-unrelated-bucket" False

echo "All CC6.7 detection tests passed."