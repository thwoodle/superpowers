#!/usr/bin/env bash
set -euo pipefail

epoch="$(date +%s)"
email="$(git config --get user.email 2>/dev/null || true)"
name="$(git config --get user.name 2>/dev/null || true)"
username=""

if [[ -n "$email" ]]; then
  username="${email%@*}"
  username="${username%+gh}"
fi

if [[ -z "$username" && -n "$name" ]]; then
  username="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/./g; s/^\.+//; s/\.+$//')"
fi

if [[ -z "$username" ]]; then
  username="${USER:-unknown}"
fi

printf 'epoch=%s\nusername=%s\n' "$epoch" "$username"
