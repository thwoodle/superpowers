---
name: jenkins-build-logs
description: Use when you need Jenkins PR pipeline diagnostics for dlp-scanner-style jobs, especially to pull console logs, identify failing stages, and extract SonarQube quality-gate status, dashboard URLs, project keys, and actionable error lines.
---

# Jenkins Build Logs

## Overview

Fetch Jenkins PR build output via API, then extract failure context quickly (stage failure, Sonar status, and top errors).

## Workflow

1. Confirm Jenkins credentials are present: `JENKINS_USERNAME` and `JENKINS_API_TOKEN`.
2. Fetch raw console text for the PR job.
3. Extract targeted lines for:
- `withSonarQubeEnv`
- `sonar:sonar`
- `Project key:`
- `ANALYSIS SUCCESSFUL`
- `Quality gate is`
- `ERROR|FAILURE|Exception`
4. Summarize only actionable failures and include the Jenkins build URL.

## Commands

Use the bundled script:
- `scripts/fetch_pr_console.sh cloudsec-delphi-dlp-scanner 835 1`

Direct API pattern:
- `https://jenkins-delphi.cdaas.umbrella.com/job/Delphi_GHC/job/<job-name>/job/PR-<pr>/1/consoleText`

## Resources

### scripts/
- `fetch_pr_console.sh`: Fetches console text and prints a focused failure/Sonar slice for fast triage.
