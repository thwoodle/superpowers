---
name: linked-dependencies
description: Use when an agent needs to work across the current repo and one or more local dependency repos, especially to create a local-only dependencies directory, discover repos under a shared workspace, symlink them into the current repo, and report multi-repo changes and verification
---

# Linked Dependencies

Use this skill when the task may require changes in both the current repository and a local dependency repository. Typical triggers:

- "make changes across this repo and a library repo"
- "link another local repo into this project"
- "set up a dependencies directory with symlinks"
- "update the dependency and the consumer"
- "search Desktop/code and link the repo if needed"

## Hard Rule

When this skill is used, dependency work MUST be done through a symlink to the real local repository.

- Do not create a clean clone under `dependencies/` as part of the normal workflow.
- Do not treat a fresh clone as an acceptable fallback for branching, pulling, or editing.
- If the real local repo cannot be used safely through the symlink, stop and ask the user how to proceed instead of cloning.

## Required workflow

1. Resolve the current repo root and ensure local setup:

```bash
bash .codex/skills/linked-dependencies/scripts/ensure_dependencies_dir.sh
```

2. Inspect existing links before creating new ones:

```bash
bash .codex/skills/linked-dependencies/scripts/list_links.sh
```

3. If the needed repo is not linked, search the local workspace. Default search base is `/Users/thwoodle/Desktop/code`, but scripts accept an override:

```bash
bash .codex/skills/linked-dependencies/scripts/find_repo.sh repo-name
```

4. Create the symlink only after resolving to the intended repo:

```bash
bash .codex/skills/linked-dependencies/scripts/link_repo.sh repo-name
```

5. Before editing, confirm the linked repo is actually the intended source repo:
- check `git remote -v`
- check the active branch and whether the worktree is usable
- if the linked repo is a placeholder checkout, dirty in a way that blocks the task, or has a local `origin` that points to a non-pushable path, stop and fix that first

6. If the linked repo is the real source repo and `origin` points at the correct remote, repair it in place through that repo:
- stash local changes with `git stash push -u`
- move to the intended base branch, usually `master`
- pull/update that branch
- only continue once the real repo is clean and current

7. Before making any code changes in any touched repo, create or switch to a dedicated feature branch. If the task is tied to a ticket, use the ticket number as the branch name unless the user asks for a different convention.

8. If the linked repo is not safely usable after inspection or the in-place stash/update flow would disturb user work, stop and ask before proceeding. Do not clone a substitute repo.

9. Make changes in the main repo and linked repo as needed. Treat each linked repo as its own git repo for status, verification, and commits.

10. Verify each changed repo using that repo's own standards. Do not assume one repo's test command is valid for another.

11. Report outcomes grouped by repo:
- files changed
- verification run
- unresolved cross-repo dependencies or follow-up work

## Safety rules

- Keep ignore behavior local to `.git/info/exclude`. Do not modify tracked `.gitignore` files unless the user explicitly asks.
- Prefer idempotent setup. Running the scripts repeatedly should be safe.
- If a symlink already exists and points to the expected target, leave it alone.
- If a path already exists but does not match the intended target, stop and ask before replacing it.
- If repo discovery returns multiple matches, do not guess. Present the candidates and ask which repo to use.
- If one match is a repo shell or placeholder and another is the real source repo, prefer the real source repo and say why.
- Accessing a linked repo through the symlink path should behave like accessing the real path. Either is acceptable for edits and git commands.
- If the real source repo is usable and points at the correct remote, stash and update it in place through the symlinked repo instead of cloning a second copy.
- Never create a personal clean clone as part of this skill's workflow. If the real repo is too dirty, ambiguous, or risky to repair in place, stop and ask the user.
- Do not start implementation on `main` or `master` in any touched repo unless the user explicitly approves that.
- Prefer symlinking the real repo into `dependencies/` even when that repo already exists elsewhere in the workspace.

## Script reference

- `scripts/ensure_dependencies_dir.sh`
  - Creates `dependencies/` under the current repo root and adds `dependencies/` to `.git/info/exclude`.
- `scripts/find_repo.sh`
  - Searches for git repos by exact or partial directory name.
- `scripts/link_repo.sh`
  - Creates a symlink in `dependencies/` to a resolved or explicit repo path.
- `scripts/list_links.sh`
  - Prints current dependency symlinks and resolved targets.
- `scripts/git_status_across_links.sh`
  - Shows `git status --short` for the main repo and each linked dependency repo.

## Reporting expectations

In the final response, separate the work by repository. For each repo touched, include:

- repo path
- what changed
- what verification ran
- current git status if relevant

If the task only set up links and made no code changes, say that explicitly.
