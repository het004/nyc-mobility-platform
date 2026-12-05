# Week 1 setup runbook

## 0. AWS account hygiene (once)
- Enable MFA on the root user; do not create root access keys.
- Create an admin IAM Identity Center user or IAM user for daily work; configure `aws configure sso` (or keys) locally.
- Confirm `aws sts get-caller-identity` shows the account you expect.

## 1. Bootstrap remote state (once, local state)
```
cd infra/terraform/bootstrap
terraform init && terraform apply
terraform output   # note state_bucket
```

## 2. Create the Databricks workspace on AWS
Do this first in the Databricks account console (Premium tier, region us-east-1), following the
current Databricks "create a workspace" guide. It creates a cross-account IAM role and a root S3
bucket. Attach a Unity Catalog metastore to the workspace. Keep clusters small and set
auto-termination to 10 to 15 minutes.

## 3. Apply the AWS infrastructure (dev)
```
cd infra/terraform
cp example.tfvars dev.tfvars     # fill in values; *.tfvars is gitignored
terraform init -backend-config="bucket=<state_bucket>"
terraform apply -var-file=dev.tfvars
```
Keep `enable_self_assume = false` for this first apply.

## 4. Create the storage credential
In Databricks: Catalog > External data > Credentials > Create credential (AWS IAM role).
Use the `uc_storage_role_arn` output. Databricks shows an external ID and the trust policy it expects.
Put the external ID in `uc_external_id`, set `enable_self_assume = true`, and apply again.
Name the credential `mobility_uc_dev`, then use "Test" to validate access.

## 5. Create catalogs and schemas
Fill in and run `infra/databricks/setup_catalogs.sql`.

## 6. Verify
- `SHOW SCHEMAS IN mobility_dev;` returns bronze, silver, gold.
- Create and drop a test Delta table in `mobility_dev.bronze`.
- Check a file written to the landing bucket is visible through the external location.
- Confirm an AWS Budget exists and the alert email is subscribed.

## 7. Repeat for prod later (env = "prod") once dev is stable
