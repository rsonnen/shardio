.DEFAULT_GOAL := help
.PHONY: help install format format-check lint typecheck test test-slow all audit build clean

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "%-18s %s\n", $$1, $$2}'

install: ## Build the venv (uv sync)
	uv sync

format: ## Format src, tests and scripts in place
	uv run ruff format src tests scripts

format-check: ## Fail if src, tests or scripts are not formatted
	uv run ruff format --check src tests scripts

lint: ## ruff check
	uv run ruff check src tests scripts

typecheck: ## mypy --strict on src, tests and scripts
	uv run mypy

test: ## Unit tests (skips the slow marker)
	uv run pytest

test-slow: ## Large-disk / long-running tests only
	uv run pytest -m slow

all: format-check lint typecheck test ## Every quality gate

audit: ## Fail on known advisories in the locked packages this platform installs
	uv export --frozen --no-emit-project --all-groups --format requirements.txt -q -o .audit-requirements.txt
	uv run pip-audit --strict --disable-pip -r .audit-requirements.txt; status=$$?; rm -f .audit-requirements.txt; exit $$status

build: ## Build sdist and wheel into dist/
	uv build

clean: ## Remove caches
	rm -rf .pytest_cache .ruff_cache .mypy_cache
