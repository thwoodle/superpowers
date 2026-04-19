#!/usr/bin/env bash
set -euo pipefail

repo_root="${1:-$(pwd)}"
repo_root="$(cd "$repo_root" && pwd)"

git_dir="$(git -C "$repo_root" rev-parse --git-dir 2>/dev/null || true)"
if [[ -z "$git_dir" ]]; then
  echo "Not a git repository: $repo_root" >&2
  exit 1
fi

if [[ "$git_dir" != /* ]]; then
  git_dir="$repo_root/$git_dir"
fi

exclude_file="$git_dir/info/exclude"
dependencies_dir="$repo_root/dependencies"

mkdir -p "$dependencies_dir"

if [[ ! -e "$exclude_file" ]]; then
  mkdir -p "$(dirname "$exclude_file")"
  : > "$exclude_file"
fi

if ! grep -Fxq "dependencies/" "$exclude_file"; then
  printf '\ndependencies/\n' >> "$exclude_file"
fi

printf 'repo_root=%s\n' "$repo_root"
printf 'dependencies_dir=%s\n' "$dependencies_dir"
printf 'exclude_file=%s\n' "$exclude_file"
