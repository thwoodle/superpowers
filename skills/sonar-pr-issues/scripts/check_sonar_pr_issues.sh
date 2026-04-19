#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <project-key> <pr-number> [page-size]" >&2
  echo "Example: $0 com.cisco.sig.scanner:dlp-scanner 835 500" >&2
  exit 1
fi

if [[ -z "${SONAR_TOKEN:-}" ]]; then
  echo "SONAR_TOKEN must be set" >&2
  exit 1
fi

PROJECT_KEY="$1"
PR_NUMBER="$2"
PAGE_SIZE="${3:-500}"
BRANCH="pr-${PR_NUMBER}"
SONAR_HOST_URL="${SONAR_HOST_URL:-https://sonar.cdaas.umbrella.com}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

GATE_JSON="${TMP_DIR}/gate.json"
ALL_JSON="${TMP_DIR}/all_issues.json"
NEW_JSON="${TMP_DIR}/new_issues.json"

curl -sS -u "${SONAR_TOKEN}:" \
  "${SONAR_HOST_URL}/api/qualitygates/project_status?projectKey=${PROJECT_KEY}&branch=${BRANCH}" \
  -o "${GATE_JSON}"

curl -sS -u "${SONAR_TOKEN}:" \
  "${SONAR_HOST_URL}/api/issues/search?componentKeys=${PROJECT_KEY}&branch=${BRANCH}&resolved=false&ps=${PAGE_SIZE}" \
  -o "${ALL_JSON}"

curl -sS -u "${SONAR_TOKEN}:" \
  "${SONAR_HOST_URL}/api/issues/search?componentKeys=${PROJECT_KEY}&branch=${BRANCH}&inNewCodePeriod=true&resolved=false&ps=${PAGE_SIZE}" \
  -o "${NEW_JSON}"

echo "=== Context ==="
echo "Host: ${SONAR_HOST_URL}"
echo "Project: ${PROJECT_KEY}"
echo "Branch: ${BRANCH}"
echo

echo "=== Quality Gate ==="
jq -r '.projectStatus.status as $s | "Status: \($s)"' "${GATE_JSON}"
jq -r '.projectStatus.conditions[] | select(.status == "ERROR") | "- " + .metricKey + ": actual=" + (.actualValue // "n/a") + ", threshold=" + (.errorThreshold // "n/a")' "${GATE_JSON}"
echo

echo "=== Counts ==="
echo "Open issues: $(jq -r '.paging.total' "${ALL_JSON}")"
echo "New-code issues: $(jq -r '.paging.total' "${NEW_JSON}")"
echo

echo "=== New-Code Issues ==="
jq -r '.issues[] | [.severity,.type,.rule,.component,.line,.message] | @tsv' "${NEW_JSON}"
echo

echo "=== All Open Issues ==="
jq -r '.issues[] | [.severity,.type,.rule,.component,.line,.message] | @tsv' "${ALL_JSON}"
