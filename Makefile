.PHONY: help install man dev test lint format fuzz type-check security clean examples doc-coverage docs complexity completions demo check

PYTHON ?= python3
POETRY ?= poetry
MAN_PYTHON ?= $(POETRY) run python

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# GNUmakefile, which GNU make reads first, has the Unix install contract.
ifndef GNUMAKEFILE_LOADED
install: ## Install production dependencies
	$(POETRY) install --only main
endif

dev: ## Install all dependencies (including dev)
	$(POETRY) install

test: ## Run tests with the 100% line+branch coverage gate
	$(POETRY) run pytest tests/ \
		--cov=bankstatementparser_mcp --cov-branch \
		--cov-report=term-missing --cov-fail-under=100 -v

lint: ## Run linters (ruff + black check)
	$(POETRY) run ruff check bankstatementparser_mcp/ tests/ fuzz/
	$(POETRY) run black --check bankstatementparser_mcp/ tests/ fuzz/

format: ## Auto-format code (ruff fix + black)
	$(POETRY) run ruff check --fix bankstatementparser_mcp/ tests/ fuzz/
	$(POETRY) run black bankstatementparser_mcp/ tests/ fuzz/

fuzz: ## Fuzz the MCP tools with Atheris for 60s (Linux x86_64, Python 3.12+)
	$(POETRY) install --with fuzz
	$(POETRY) run python fuzz/fuzz_tools.py -max_total_time=60

type-check: ## Run mypy type checking
	$(POETRY) run mypy bankstatementparser_mcp/

security: ## Run security scan (bandit)
	$(POETRY) run bandit -r bankstatementparser_mcp/ -c pyproject.toml

man: ## Generate the manual pages in build/man from the CLI definition
	$(MAN_PYTHON) scripts/gen_cli_docs.py --out-dir $(or $(BUILD),build)

clean: ## Remove build artifacts and caches
	rm -rf build/ dist/ *.egg-info .eggs/
	rm -rf .pytest_cache/ .mypy_cache/ .ruff_cache/ htmlcov/
	rm -rf coverage.xml .coverage
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name '*.pyc' -delete 2>/dev/null || true

examples: ## Verify example scripts run
	$(POETRY) run python examples/01_mcp_tools.py
	$(POETRY) run python examples/02_validate_pipeline.py
	$(POETRY) run python examples/03_parse_bank_replies.py

doc-coverage: ## Enforce the 100% docstring coverage gate
	$(POETRY) run interrogate -c pyproject.toml -v bankstatementparser_mcp

# Generated from the server's own argparse parser
# (bankstatementparser_mcp.completion.parser) by shtab, so they cannot
# drift from the flags; CI regenerates them and fails on a difference.
completions: ## Generate bash and zsh completions into completions/
	mkdir -p completions
	$(POETRY) run shtab --shell=bash --prog bankstatementparser-mcp \
		bankstatementparser_mcp.completion.parser > completions/bankstatementparser-mcp.bash
	$(POETRY) run shtab --shell=zsh --prog bankstatementparser-mcp \
		bankstatementparser_mcp.completion.parser > completions/_bankstatementparser-mcp

docs: ## Build the user manual (mkdocs --strict) into site/
	$(POETRY) install --with docs
	NO_MKDOCS_2_WARNING=1 $(POETRY) run mkdocs build --strict

demo: ## Render the README demo GIF with VHS
	vhs .github/demo.tape

# Per-function ceilings (cyclomatic 10, cognitive 15, Halstead 30,
# 60 lines; 500 lines per file) against scripts/complexity_baseline.json,
# which may only shrink. Record an improvement with
# `python3 scripts/check_complexity.py --update`.
complexity: ## Enforce the complexity baseline
	$(PYTHON) scripts/check_complexity.py

check: lint type-check complexity test doc-coverage examples ## Run all gates
