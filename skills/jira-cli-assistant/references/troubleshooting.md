# Jira CLI Troubleshooting

Use this file when Jira CLI commands fail or return unexpected results.

## Fast diagnostic sequence

```bash
jira version
jira me
jira serverinfo
jira --debug issue list --plain
```

## Common failures

### Authentication failure (401/403)

1. Re-check configured account with `jira me`.
2. Re-run `jira init` if credentials/token changed.
3. Confirm auth mode matches server setup (`basic`, `bearer`, or `mtls`).

### Wrong project context

1. Inspect default config path shown in `jira --help`.
2. Re-run command with explicit `-p <PROJECT>`.
3. Verify issue key belongs to the expected project.

### Transition or edit rejected

1. Check available fields/options with relevant `--help` command.
2. View current issue state via `jira issue view <KEY> --plain`.
3. Retry with valid target state and required fields.

### TLS or self-signed certificate issues

1. Prefer fixing trust/cert setup.
2. Use insecure mode only when explicitly approved and environment is controlled.

## Debugging rule

When a command fails, rerun with `--debug` and include:

- exact command (redact secrets)
- stderr message
- project context (`-p` or default)
- next proposed correction
