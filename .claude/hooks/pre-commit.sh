#!/usr/bin/env bash
# pre-commit hook — runs before every agent-initiated commit
# Add checks here: lint, format, type-check, secrets scan

set -euo pipefail

echo "[agent/pre-commit] running pre-commit checks..."

# --- Secrets scan ---
# Refuse to commit files containing likely secrets
if git diff --cached --name-only | xargs grep -lE \
  '(PRIVATE KEY|api_key\s*=|password\s*=|secret\s*=|token\s*=)' \
  2>/dev/null; then
  echo "[agent/pre-commit] BLOCKED: possible secret detected in staged files"
  echo "  Review the flagged files above and remove secrets before committing."
  exit 1
fi

# --- .env guard ---
if git diff --cached --name-only | grep -qE '\.env(\.|$)'; then
  echo "[agent/pre-commit] BLOCKED: .env file staged for commit"
  exit 1
fi

echo "[agent/pre-commit] all checks passed"
exit 0
