# ADR 0001: Delta Lake on S3 with Unity Catalog

Status: Accepted

## Context
The platform needs ACID tables, schema evolution, time travel, incremental ingestion and
governance (access control, lineage), at a scale of hundreds of millions of rows.

## Decision
Store all tables as Delta Lake on S3, run them on Databricks, and govern them with Unity Catalog.
Use one catalog per environment (`mobility_dev`, `mobility_prod`), each with `bronze`, `silver`
and `gold` schemas. Bronze is append-only; Silver is typed, deduplicated and validated; Gold holds
the star schema, marts, ML features and forecasts.

## Consequences
- Needs a Databricks Premium-tier workspace for Unity Catalog (trial or paid).
- Needs an IAM role, storage credential and external location per environment.
- Dev and prod are separated by catalog and bucket, so promotion goes through CI/CD only.
