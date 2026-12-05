# ADR 0002: AWS as the cloud provider

Status: Accepted (supersedes the initial GCP plan)

## Context
The original plan used GCP. The project owner has an AWS free-tier account, and Databricks on AWS
is the most mature deployment of the platform.

## Decision
Use AWS in us-east-1: S3 (landing and lake), Kinesis (streaming), Lambda / ECS Fargate
(ingestion and API), EventBridge Scheduler, Secrets Manager, CloudWatch and AWS Budgets.
Databricks, Delta Lake, Unity Catalog, MLflow and Asset Bundles are unchanged.

## Consequences
- Databricks compute is billed separately from the AWS free tier; keep clusters small and auto-terminating.
- Kinesis has no free tier; build streaming last and tear it down after demos.
- Budget alerts are provisioned from day one in Terraform.
