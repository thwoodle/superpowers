#!/usr/bin/env bash
set -euo pipefail

repo_root="${1:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
repo_root="$(cd "$repo_root" && pwd)"
dependencies_dir="$repo_root/dependencies"

print_status() {
  local repo="$1"
  echo "== $repo =="
  if git -C "$repo" rev-parse --show-toplevel >/dev/null 2>&1; then
    git -C "$repo" status --short || true
  else
    echo "not a git repo"
  fi
  echo
}

print_status "$repo_root"

if [[ ! -d "$dependencies_dir" ]]; then
  exit 0
fi

while IFS= read -r link_path; do
  resolved="$(cd "$(dirname "$link_path")" && cd "$(readlink "$link_path")" && pwd)"
  print_status "$resolved"
done < <(find "$dependencies_dir" -mindepth 1 -maxdepth 1 -type l | sort)
