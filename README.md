# NYC Mobility Intelligence Platform

End-to-end data engineering project on AWS + Databricks: ingestion from NYC TLC trip data,
weather, collisions and events through a Bronze / Silver / Gold lakehouse, to dashboards, ML
demand forecasting, anomaly detection and a GenAI Mobility Copilot.

See `docs/` for ADRs, data contracts and runbooks, and the project overview PDF for scope.

## Status
- [ ] Week 1: Foundation (repo, Terraform, Databricks workspace, Unity Catalog, CI, ADRs)
- [ ] Week 2: Batch ingestion (TLC connector, S3 landing, Auto Loader into Bronze)
- [ ] Week 3: Silver layer
- [ ] Week 4: Enrichment
- [ ] Week 5: Gold and dashboard
- [ ] Week 6: Streaming
- [ ] Week 7: ML and API
- [ ] Week 8: Copilot (text-to-SQL)
- [ ] Week 9: Copilot (insights)
- [ ] Week 10: Production polish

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
infra/terraform/   infra/databricks/
ingestion/  replay_service/  pipelines/  ml/  api/  copilot/  dashboards/  tests/
```
# CI workflow test

README update: testing the Terraform CI workflow with a new pull request.
