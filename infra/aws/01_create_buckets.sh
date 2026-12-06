#!/usr/bin/env bash
# Creates the landing and lake buckets for one environment. Safe to re-run.
set -euo pipefail
PROJECT="${PROJECT:-nyc-mobility}"
ENV="${ENV:-dev}"
REGION="${REGION:-ap-southeast-2}"
export AWS_DEFAULT_REGION="$REGION"  # the org SCP denies S3 calls sent to other regions
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

for kind in landing lake; do
  B="${PROJECT}-${ENV}-${kind}-${ACCOUNT_ID}"
  if aws s3api head-bucket --bucket "$B" 2>/dev/null; then
    echo "exists: $B"
  else
    if [ "$REGION" = "us-east-1" ]; then
      aws s3api create-bucket --bucket "$B" --region "$REGION"
    else
      aws s3api create-bucket --bucket "$B" --region "$REGION" \
        --create-bucket-configuration "LocationConstraint=$REGION"
    fi
    echo "created: $B"
  fi
  aws s3api put-bucket-versioning --bucket "$B" --versioning-configuration Status=Enabled
  aws s3api put-bucket-encryption --bucket "$B" --server-side-encryption-configuration \
    '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  aws s3api put-public-access-block --bucket "$B" --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  aws s3api put-bucket-lifecycle-configuration --bucket "$B" \
    --lifecycle-configuration "file://infra/aws/policies/lifecycle.json"
done
echo "Landing: ${PROJECT}-${ENV}-landing-${ACCOUNT_ID}"
echo "Lake:    ${PROJECT}-${ENV}-lake-${ACCOUNT_ID}"
