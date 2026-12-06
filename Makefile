.PHONY: lint fmt test
lint:
	ruff check . && ruff format --check .
fmt:
	ruff format .
test:
	pytest -q
