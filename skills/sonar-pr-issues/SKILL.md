---
name: sonar-pr-issues
description: Use when you need to inspect SonarQube issues for a pull request branch, especially to explain quality gate failures, isolate new-code issues, and list actionable rule/file/line findings.
---

# Sonar PR Issues

## Overview

Query SonarQube APIs for a PR branch and return a triage-ready summary: gate status, failing conditions, and issue details.

## Workflow

1. Ensure `SONAR_TOKEN` is set.
2. Use `scripts/check_sonar_pr_issues.sh` with project key and PR number.
3. Prioritize `inNewCodePeriod=true` issues first because they usually drive PR gate failures.
4. Report findings with severity, rule, file, line, and message.

## Command

- `scripts/check_sonar_pr_issues.sh com.cisco.sig.scanner:dlp-scanner 835`

Optional host override:
- `SONAR_HOST_URL=https://sonar.cdaas.umbrella.com scripts/check_sonar_pr_issues.sh <project-key> <pr-number>`

## Output Expectations

- Quality gate overall status.
- Exact gate conditions in `ERROR` state.
- Total open issues and total new-code issues.
- Flat issue list with: severity, type, rule, file, line, message.

## Resources

### scripts/
- `check_sonar_pr_issues.sh`: Read-only Sonar API checker for PR branch issue triage.
