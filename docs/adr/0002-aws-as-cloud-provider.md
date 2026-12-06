# ADR 0002: AWS (ap-southeast-2) as the cloud provider

Status: Accepted (supersedes the initial GCP plan)

## Context
The original plan used GCP. The project owner has an AWS free-tier account, and Databricks on AWS
is a mature deployment of the platform. The account belongs to an AWS Organization whose service
control policy (`AdvancedModeRegionRestrictionSecurityControlPolicy`) denies workload services
outside `ap-southeast-2`; `us-east-1` and `us-west-2` permit only global and control-plane actions.

## Decision
Use AWS in ap-southeast-2 (Sydney): S3, Kinesis, Lambda / ECS Fargate, EventBridge Scheduler,
Secrets Manager and CloudWatch. IAM, STS and AWS Budgets are global and used from us-east-1 as allowed.
Databricks, Delta Lake, Unity Catalog, MLflow and Asset Bundles are unchanged. The SCP is left as is.

## Consequences
- The Databricks workspace and any CloudFormation stacks must be created in ap-southeast-2.
- Databricks compute is billed separately from the AWS free tier; keep clusters small and auto-terminating.
- Kinesis has no free tier; build streaming last and tear it down after demos.
- Bedrock invocation is exempt from the region restriction; model availability still varies by region.