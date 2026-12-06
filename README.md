# NYC Mobility Intelligence Platform

End-to-end data engineering project on AWS + Databricks: NYC TLC trip data, weather, collisions
and events through a Bronze / Silver / Gold lakehouse, to dashboards, ML demand forecasting,
anomaly detection and a GenAI Mobility Copilot.

## Status
- [ ] Week 1: Foundation (repo, AWS setup, Databricks workspace, Unity Catalog, CI, ADRs)
- [ ] Week 2: Batch ingestion (TLC connector, S3 landing, Auto Loader into Bronze)
- [ ] Week 3: Silver layer
- [ ] Week 4: Enrichment
- [ ] Week 5: Gold and dashboard
- [ ] Week 6: Streaming
- [ ] Week 7: ML and API
- [ ] Week 8: Copilot (text-to-SQL)
- [ ] Week 9: Copilot (insights)
- [ ] Week 10: Production polish (including Terraform for S3, IAM, budgets)

## Quick start
```
python -m venv .venv && source .venv/bin/activate
pip install ruff pytest
make lint test
```
Infrastructure setup: `docs/runbook/week1-setup.md`.

## Layout
```
docs/adr/  docs/data_contracts/  docs/runbook/
infra/aws/ (CLI scripts, policy templates)   infra/databricks/ (SQL)
ingestion/  replay_service/  pipelines/  ml/  api/  copilot/  dashboards/  tests/
```
