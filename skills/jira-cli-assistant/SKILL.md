---
name: jira-cli-assistant
description: Work with Jira through an installed `jira` CLI (ankitpokhrel/jira-cli). Use when tasks involve configuring Jira CLI, listing/filtering issues, viewing issue details, creating/updating/moving issues, adding comments, assigning work, working with epics/sprints, or producing concise ticket summaries from terminal output.
---

# Jira CLI Assistant

Run Jira workflows through `jira` CLI with predictable, reviewable terminal commands.

## Quick Start Workflow

1. Confirm CLI availability with `jira --help`.
2. Prefer running Jira commands from a shell that sources the user's login/profile config if auth env vars may live there. Example: `source ~/.bash_profile >/dev/null 2>&1; jira me`.
3. Confirm auth/session with `jira me`.
4. If auth fails because config is missing, initialize the CLI non-interactively with explicit cloud/server/login/project/board values. Example: `jira init --installation cloud --server https://<org>.atlassian.net --login <email> --project <PROJECT> --board "<BOARD>" --force`.
5. Resolve project context with `-p <PROJECT>` when request spans multiple projects.
6. Prefer read operations first (`list`, `view`) before mutating operations (`create`, `edit`, `move`, `comment add`).
7. After each mutating operation, verify with `jira issue view <KEY> --plain`.

## Auth and Init Notes

- `jira` needs both valid auth material and a generated config file.
- If `jira me` says an API token is required, check whether the shell can actually see `JIRA_API_TOKEN`.
- If the token exists but `jira` still is not usable, run `jira init`.
- Avoid interactive `jira init` prompts. Supply `--board` explicitly or the CLI may stop for board selection.
- For reproducible automation, prefer:

```bash
source ~/.bash_profile >/dev/null 2>&1
jira init --installation cloud --server https://<org>.atlassian.net --login <email> --project <PROJECT> --board "<BOARD>" --force
jira me
```

## Command Selection

Map user intent to command family first, then inspect exact flags with help:

- Discover command syntax: `jira <command> <subcommand> --help`
- Find issues: `jira issue list ...`
- Inspect one issue: `jira issue view <KEY> ...`
- Create issue: `jira issue create ...`
- Update metadata/text: `jira issue edit <KEY> ...`
- Transition status: `jira issue move <KEY> <STATE> ...`
- Add discussion: `jira issue comment add <KEY> ...`
- Assign: `jira issue assign <KEY> ...`
- Open in browser: `jira open <KEY>`

If flag uncertainty exists, run `--help` for that exact subcommand before execution.

## Operational Rules

- Use explicit flags rather than relying on interactive prompts when reproducibility matters.
- Use `--raw` for machine parsing requests and summarize JSON output for users.
- Use `--plain` for stable human-readable output in terminal workflows.
- Avoid destructive commands (`delete`) unless user explicitly asks.
- Echo assumptions for project key, issue type, priority, and target status before mutating when input is ambiguous.

## Common Task Patterns

### Triage and summarize backlog

1. Run `jira issue list` with relevant filters (`--assignee`, `--status`, `--priority`, `--created`, `--jql`).
2. If user wants export-like output, run with `--plain` and optional `--columns`.
3. Return grouped summary: blockers, in-progress, ready-next, done.

### Create issue from natural-language request

1. Derive `summary`, `type`, `priority`, `labels`, and `body` from user text.
2. Run `jira issue create` with explicit flags.
3. Verify created issue key from output.
4. Run `jira issue view <KEY> --plain` and report key fields.

### Move issue through workflow

1. Confirm current status using `jira issue view <KEY> --plain`.
2. Transition with `jira issue move <KEY> <STATE>`.
3. If provided, attach transition note via `--comment`.
4. Re-open issue details and confirm status changed.

### Add implementation update or handoff note

1. Draft concise comment body from user context.
2. Run `jira issue comment add <KEY> "..."` or use `--template -` for multiline text.
3. Confirm by viewing issue comments count with `jira issue view <KEY> --comments N`.

### Update existing ticket(s) with design notes

1. Read the issue first with `jira issue view <KEY> --plain`.
2. Prefer adding a comment for design updates unless the user explicitly asks to edit the issue body.
3. Put the design into a concise structure: current behavior, proposed change, failure handling, verification plan.
4. After commenting, verify with `jira issue view <KEY> --plain`.

## Output Expectations

Return concise status in this shape after command sequences:

- `Action`: command goal completed
- `Issue(s)`: keys touched
- `Result`: key field changes (status, assignee, priority, comments)
- `Next`: optional next command if user asked for follow-up
- Always include Jira links for every touched issue at the end of the response.

Example:

- `Links`: [UDLP-17647](https://cisco-sbg.atlassian.net/browse/UDLP-17647), [UDLP-17650](https://cisco-sbg.atlassian.net/browse/UDLP-17650)

## References

Load these only when needed:

- For command snippets and intent-to-command mapping, read `references/commands.md`.
- For auth/config/debug failures, read `references/troubleshooting.md`.
