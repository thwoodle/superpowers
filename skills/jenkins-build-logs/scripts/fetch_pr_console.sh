#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <job-name> <pr-number> [build-number]" >&2
  echo "Example: $0 cloudsec-delphi-dlp-scanner 835 1" >&2
  exit 1
fi

if [[ -z "${JENKINS_USERNAME:-}" || -z "${JENKINS_API_TOKEN:-}" ]]; then
  echo "JENKINS_USERNAME and JENKINS_API_TOKEN must be set" >&2
  exit 1
fi

JOB_NAME="$1"
PR_NUMBER="$2"
BUILD_NUMBER="${3:-1}"
BASE_URL="https://jenkins-delphi.cdaas.umbrella.com"
CONSOLE_URL="${BASE_URL}/job/Delphi_GHC/job/${JOB_NAME}/job/PR-${PR_NUMBER}/${BUILD_NUMBER}/consoleText"

TMP_FILE="$(mktemp)"
trap 'rm -f "$TMP_FILE"' EXIT

curl -sS -u "${JENKINS_USERNAME}:${JENKINS_API_TOKEN}" "${CONSOLE_URL}" > "$TMP_FILE"

echo "=== Jenkins URL ==="
echo "${BASE_URL}/job/Delphi_GHC/job/${JOB_NAME}/job/PR-${PR_NUMBER}/${BUILD_NUMBER}/"
echo
echo "=== Focused Sonar/Failure Lines ==="
rg -n "withSonarQubeEnv|sonar:sonar|Project key:|ANALYSIS SUCCESSFUL|Quality gate is|\b(ERROR|FAILURE|Exception)\b" "$TMP_FILE" | sed -n '1,220p'
