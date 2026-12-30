SHELL := /usr/bin/env bash

.PHONY: help validate lint test clean

help:
	@echo "Available commands:"
	@echo "  make validate  - Validate workflow YAML and shell script syntax"
	@echo "  make lint      - Run Python and shell syntax checks"
	@echo "  make test      - Execute automated test suite"
	@echo "  make clean     - Clean temporary Python cache files"

validate:
	python3 -c "import glob, yaml; [yaml.safe_load(open(f)) for f in glob.glob('.github/workflows/*.yml')]; print('Workflow YAML valid.')"
	bash -n scripts/check_quality_gate.sh scripts/run_sonar_scanner.sh scripts/healthcheck.sh

lint:
	python3 -m py_compile scripts/sonar_api_client.py tests/test_validation.py
	bash -n scripts/check_quality_gate.sh scripts/run_sonar_scanner.sh scripts/healthcheck.sh

test:
	python3 -m pytest -v

clean:
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -exec rm -rf {} +
