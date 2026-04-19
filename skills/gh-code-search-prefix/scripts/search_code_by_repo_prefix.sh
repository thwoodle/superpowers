#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 3 ] || [ "$#" -gt 4 ]; then
  echo "Usage: $0 <org> <repo_prefix> <query> [limit]" >&2
  exit 1
fi

ORG="$1"
REPO_PREFIX="$2"
QUERY="$3"
LIMIT="${4:-500}"

if ! command -v gh >/dev/null 2>&1; then
  echo "Error: gh is not installed or not in PATH." >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "Error: jq is not installed or not in PATH." >&2
  exit 1
fi

gh search code "${QUERY} org:${ORG}" \
  --limit "${LIMIT}" \
  --json repository,path,url \
| jq -r --arg prefix "${REPO_PREFIX}" '
  .[]
  | select(.repository.name | startswith($prefix))
  | "\(.repository.name)\t\(.path)\t\(.url)"
'
