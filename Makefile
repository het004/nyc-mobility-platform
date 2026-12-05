.PHONY: lint test fmt tf-fmt
lint:
	ruff check . && ruff format --check .
fmt:
	ruff format .
test:
	pytest -q
tf-fmt:
	terraform fmt -recursive infra/terraform
