---
name: gh-code-search-prefix
description: Search GitHub code across an org, then locally filter results by repository name prefix.
---

# GitHub Code Search by Repo Prefix

Use this skill when you want to search for a code symbol, function name, string, or pattern across a GitHub organization, but only keep matches from repositories whose names start with a given prefix.

## What It Does

This skill:
1. Runs `gh search code` across an org
2. Fetches JSON results
3. Filters them locally by `repository.name.startswith(prefix)`

This is useful because `gh search code` supports `org:<org>` and exact `repo:<owner/name>`, but not repo-name prefix matching.

## Requirements

- `gh` authenticated to GitHub
- `jq` installed

## Usage

```bash
./scripts/search_code_by_repo_prefix.sh <org> <repo_prefix> <query> [limit]
```

### Arguments

- `org`: GitHub org name
- `repo_prefix`: repository name prefix to keep
- `query`: code search query, such as a function name or symbol
- `limit`: optional max results to fetch from GitHub search, default 500

### Examples

Search for `NewClient` in repos starting with `cloudsec-delphi`:

```bash
./scripts/search_code_by_repo_prefix.sh my-org cloudsec-delphi NewClient
```

Search for `AuthenticateUser` with a larger result window:

```bash
./scripts/search_code_by_repo_prefix.sh my-org cloudsec-delphi AuthenticateUser 1000
```

Search with a more complex query:

```bash
./scripts/search_code_by_repo_prefix.sh my-org cloudsec-delphi "NewClient language:go"
```

## Output

Tab-separated rows:
- Repository name
- File path
- URL

## Notes

- This is fast and simple, but only as complete as the results returned by `gh search code`.
- For maximum completeness, enumerate repos by prefix first and search each repo individually.

## Optional Shell Helper

If you want it as a reusable shell function instead of a standalone script:

```bash
gh_code_prefix() {
  local org="$1"
  local repo_prefix="$2"
  local query="$3"
  local limit="${4:-500}"

  gh search code "${query} org:${org}" \
    --limit "${limit}" \
    --json repository,path,url \
  | jq -r --arg prefix "${repo_prefix}" '
      .[]
      | select(.repository.name | startswith($prefix))
      | "\(.repository.name)\t\(.path)\t\(.url)"
    '
}
```

Example:

```bash
gh_code_prefix my-org cloudsec-delphi NewClient
```
