# Jira CLI Commands Reference

Use this file when you need concrete command examples for common requests.

## Setup and context

```bash
jira --help
jira version
jira me
jira serverinfo
jira init --help
```

## List and inspect issues

```bash
# Basic list
jira issue list

# Filter by status/assignee/priority
jira issue list --status "In Progress" --assignee alice@example.com --priority High

# Use JQL directly
jira issue list --jql 'project = ABC AND statusCategory != Done ORDER BY updated DESC'

# Plain text output for summaries/parsing
jira issue list --plain --columns key,summary,status,assignee,priority

# View one issue
jira issue view ABC-123 --plain
jira issue view ABC-123 --comments 5
jira issue view ABC-123 --raw
```

## Create and edit

```bash
# Create issue with explicit fields
jira issue create -p ABC -t Task -s "Add retry logic" -b "Implement retry with backoff" -y Medium -l backend

# Create from stdin template body
printf 'Detailed description\n\nAcceptance criteria...' | jira issue create -p ABC -t Story -s "Implement feature" --template -

# Edit issue fields (check exact flags first)
jira issue edit --help
```

## Assign, move, comment

```bash
jira issue assign ABC-123 alice@example.com
jira issue move ABC-123 "In Progress" --comment "Starting implementation"
jira issue comment add ABC-123 "Patch is up for review"
printf 'Multiline\ncomment' | jira issue comment add ABC-123 --template -
```

## Epics, boards, sprints, projects

```bash
jira project list
jira board list
jira epic list
jira epic add --help
jira sprint list
jira sprint add --help
jira sprint close --help
```

## Browser handoff

```bash
jira open ABC-123
jira open --no-browser ABC-123
```

## Notes

- Run `jira <command> <subcommand> --help` before uncommon operations.
- Prefer `--plain` for terminal-readable output and `--raw` for machine-readable output.
- Use `-p <PROJECT>` to avoid accidental default-project operations.
