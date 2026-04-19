#!/usr/bin/env bash
set -euo pipefail

repo_root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
repo_root="$(cd "$repo_root" && pwd)"
dependencies_dir="$repo_root/dependencies"

if [[ ! -d "$dependencies_dir" ]]; then
  exit 0
fi

while IFS= read -r link_path; do
  target="$(readlink "$link_path")"
  resolved="$(cd "$(dirname "$link_path")" && cd "$target" && pwd)"
  printf '%s -> %s\n' "$link_path" "$resolved"
done < <(find "$dependencies_dir" -mindepth 1 -maxdepth 1 -type l | sort)
