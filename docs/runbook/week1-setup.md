# Week 1 setup runbook (manual, AWS CLI)

Run all scripts from the repo root in bash (macOS/Linux, Git Bash or WSL on Windows).
Environment variables (defaults): `PROJECT=nyc-mobility`, `ENV=dev`, `REGION=ap-southeast-2`.

**Region:** this account's organization has a service control policy that only allows real workloads
(S3, EC2, Lambda, Kinesis, ...) in `ap-southeast-2` (Sydney). `us-east-1` and `us-west-2` allow only
global services (IAM, Budgets, STS, billing). Run `aws configure set region ap-southeast-2` once.
Always create things (including CloudFormation stacks) in `ap-southeast-2`.
Record anything you do by hand in the "Actual values" section at the bottom.

## 1. Local tools
Git, Python 3.11, Docker, AWS CLI v2, Databricks CLI. Check each with `--version`.
```
python -m venv .venv && source .venv/bin/activate
pip install ruff pytest && make lint test
```

## 2. Secure the AWS account
- MFA on the root user; no root access keys.
- Create an admin user for daily work, then `aws configure sso` (or `aws configure`).
- `aws sts get-caller-identity` must show the account you expect.

## 3. Budget alerts (do this before creating anything else)
```
BUDGET_EMAIL=you@example.com LIMIT=25 bash infra/aws/02_create_budget.sh
```
Confirm the alert email subscription in your inbox.

## 4. Buckets
```
ENV=dev bash infra/aws/01_create_buckets.sh
```
Creates `nyc-mobility-dev-landing-<account>` and `nyc-mobility-dev-lake-<account>` with versioning,
encryption, public access blocked and a lifecycle rule.

## 5. Databricks workspace
Sign up for the Databricks trial on AWS (Premium, us-east-1) and follow the current "create a workspace"
guide in the account console. Attach a Unity Catalog metastore. Set cluster auto-termination to 10-15 minutes.

## 6. IAM role for Unity Catalog (two steps)
Get the Unity Catalog master role ARN and external ID from the Databricks docs / the storage credential screen.
```
export UC_MASTER_ROLE_ARN=<from Databricks>
export UC_EXTERNAL_ID=<from Databricks>
ENV=dev bash infra/aws/03_create_uc_role.sh      # prints the role ARN
```
In Databricks: Catalog > External data > Credentials > Create credential (AWS IAM role). Name it
`mobility_uc_dev`, paste the role ARN. Databricks shows the external ID and trust policy it expects.
Then set `UC_EXTERNAL_ID` to that value and run:
```
ENV=dev bash infra/aws/04_enable_self_assume.sh
```
Use "Test" on the credential in Databricks to confirm it works.

## 7. Catalogs and schemas
Fill in and run `infra/databricks/setup_catalogs.sql` in the Databricks SQL editor.

## 8. Verify
- `SHOW SCHEMAS IN mobility_dev;` returns bronze, silver, gold.
- Create and drop a test Delta table in `mobility_dev.bronze`.
- Upload a small file to the landing bucket and confirm it is visible through the external location.
- `aws budgets describe-budgets --account-id <id> --region us-east-1` lists the budget.

## 9. Repeat for prod later
Run the scripts with `ENV=prod` and the SQL with `<env>` = prod.

## Actual values (fill in as you go)
- AWS account ID:
- Landing bucket:
- Lake bucket:
- IAM role ARN:
- Databricks workspace URL:
- Storage credential name:
