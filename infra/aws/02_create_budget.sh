#!/usr/bin/env bash
# Monthly cost budget with email alerts. Usage: BUDGET_EMAIL=you@example.com bash infra/aws/02_create_budget.sh
# AWS Budgets is a global service served from us-east-1; the org SCP allows it there.
set -euo pipefail
: "${BUDGET_EMAIL:?Set BUDGET_EMAIL}"
LIMIT="${LIMIT:-25}"
NAME="${NAME:-nyc-mobility-monthly}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

notif() {  # threshold type
  printf '{"Notification":{"NotificationType":"%s","ComparisonOperator":"GREATER_THAN","Threshold":%s,"ThresholdType":"PERCENTAGE"},"Subscribers":[{"SubscriptionType":"EMAIL","Address":"%s"}]}' \
    "$2" "$1" "$BUDGET_EMAIL"
}

aws budgets create-budget --region us-east-1 --account-id "$ACCOUNT_ID" \
  --budget "{\"BudgetName\":\"$NAME\",\"BudgetLimit\":{\"Amount\":\"$LIMIT\",\"Unit\":\"USD\"},\"TimeUnit\":\"MONTHLY\",\"BudgetType\":\"COST\"}" \
  --notifications-with-subscribers "[$(notif 50 ACTUAL),$(notif 80 ACTUAL),$(notif 100 ACTUAL),$(notif 100 FORECASTED)]"
echo "Budget $NAME created (limit \$$LIMIT/month)."
