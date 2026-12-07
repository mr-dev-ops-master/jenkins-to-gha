#!/usr/bin/env bash
# Run the same checks as the pipelines, locally
set -euo pipefail
cd "$(dirname "$0")/.."
python -m venv .venv
if [ -f .venv/Scripts/activate ]; then . .venv/Scripts/activate; else . .venv/bin/activate; fi
pip install -q pytest ruff
ruff check app tests
python -m pytest -q
