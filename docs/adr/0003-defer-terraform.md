# ADR 0003: Create AWS resources manually first, add Terraform in Week 10

Status: Accepted

## Context
The owner is new to Terraform, and Week 1 already carries a steep learning curve (Databricks on AWS,
Unity Catalog, IAM trust policies).

## Decision
Create the core AWS resources (S3 buckets, IAM role, budget) with the AWS CLI scripts in `infra/aws/`,
recording exact names and policies in the runbook. In Week 10, codify S3, IAM and budgets in Terraform
and import the existing resources.

## Consequences
- Faster start and a better understanding of each resource before automating it.
- Risk of dev/prod drift until Terraform exists; mitigated by scripts parameterised by `ENV`.
