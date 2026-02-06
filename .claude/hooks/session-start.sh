#!/bin/bash
set -euo pipefail

# Only run in remote (Claude Code on the web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

# Install pre-commit for linting and pytest/tblib for testing
pip install pre-commit pytest tblib

# Install pre-commit hook environments (ruff, typos, clang-format, etc.)
cd "$CLAUDE_PROJECT_DIR"
pre-commit install-hooks
