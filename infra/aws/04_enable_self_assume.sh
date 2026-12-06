#!/usr/bin/env bash
# Step 2 of 2: after creating the storage credential in Databricks, add the role to its own trust policy.
# Set UC_EXTERNAL_ID to the external ID Databricks shows for the credential (it may differ from step 1).
set -euo pipefail
: "${UC_MASTER_ROLE_ARN:?Set UC_MASTER_ROLE_ARN}"
: "${UC_EXTERNAL_ID:?Set UC_EXTERNAL_ID}"
PROJECT="${PROJECT:-nyc-mobility}"
ENV="${ENV:-dev}"
export AWS_DEFAULT_REGION="${REGION:-ap-southeast-2}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
ROLE="${PROJECT}-${ENV}-uc-storage-access"
SELF_ARN="arn:aws:iam::${ACCOUNT_ID}:role/${ROLE}"

TMP="$(mktemp -d)"
sed -e "s|__UC_MASTER_ROLE_ARN__|${UC_MASTER_ROLE_ARN}|g" -e "s|__UC_EXTERNAL_ID__|${UC_EXTERNAL_ID}|g" \
  -e "s|__SELF_ROLE_ARN__|${SELF_ARN}|g" infra/aws/policies/uc-trust-final.json > "$TMP/trust.json"
aws iam update-assume-role-policy --role-name "$ROLE" --policy-document "file://$TMP/trust.json"
echo "Trust policy updated for $ROLE."
