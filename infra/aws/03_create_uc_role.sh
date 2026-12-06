#!/usr/bin/env bash
# Creates the IAM role Unity Catalog assumes to reach S3 (step 1 of 2).
# Needs UC_MASTER_ROLE_ARN and UC_EXTERNAL_ID from the Databricks docs / storage credential UI.
set -euo pipefail
: "${UC_MASTER_ROLE_ARN:?Set UC_MASTER_ROLE_ARN}"
: "${UC_EXTERNAL_ID:?Set UC_EXTERNAL_ID}"
PROJECT="${PROJECT:-nyc-mobility}"
ENV="${ENV:-dev}"
export AWS_DEFAULT_REGION="${REGION:-ap-southeast-2}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
LAKE="${PROJECT}-${ENV}-lake-${ACCOUNT_ID}"
LANDING="${PROJECT}-${ENV}-landing-${ACCOUNT_ID}"
ROLE="${PROJECT}-${ENV}-uc-storage-access"
SELF_ARN="arn:aws:iam::${ACCOUNT_ID}:role/${ROLE}"

TMP="$(mktemp -d)"
sed -e "s|__UC_MASTER_ROLE_ARN__|${UC_MASTER_ROLE_ARN}|g" -e "s|__UC_EXTERNAL_ID__|${UC_EXTERNAL_ID}|g" \
  infra/aws/policies/uc-trust-initial.json > "$TMP/trust.json"
sed -e "s|__LAKE_BUCKET__|${LAKE}|g" -e "s|__LANDING_BUCKET__|${LANDING}|g" -e "s|__SELF_ROLE_ARN__|${SELF_ARN}|g" \
  infra/aws/policies/uc-storage-access.json > "$TMP/policy.json"

aws iam create-role --role-name "$ROLE" --assume-role-policy-document "file://$TMP/trust.json"
aws iam put-role-policy --role-name "$ROLE" --policy-name "${ROLE}-s3" --policy-document "file://$TMP/policy.json"
echo "Role ARN (use this in the Databricks storage credential): $SELF_ARN"
