.DEFAULT_GOAL := help

SHELL := /bin/bash

.PHONY: help
.PHONY: lint
.PHONY: format
.PHONY: format-check
.PHONY: test
.PHONY: check
.PHONY: run
.PHONY: version

help:
	@echo "basic-setup development commands"
	@echo ""
	@echo "  make lint          Run syntax checks and ShellCheck"
	@echo "  make format        Format all shell scripts"
	@echo "  make format-check  Check script formatting"
	@echo "  make test          Run automated tests"
	@echo "  make check         Run all quality checks"
	@echo "  make run           Run the application"
	@echo "  make version       Display application version"

lint:
	@bash scripts/lint.sh

format:
	@bash scripts/format.sh --write

format-check:
	@bash scripts/format.sh --check

test:
	@bats tests/

check:
	@$(MAKE) --no-print-directory lint
	@$(MAKE) --no-print-directory format-check
	@$(MAKE) --no-print-directory test

run:
	@bash basic-setup.sh

version:
	@bash basic-setup.sh --version
