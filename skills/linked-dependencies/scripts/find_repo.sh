#!/usr/bin/env bash
set -euo pipefail

base_dir="${LINKED_DEPENDENCIES_BASE_DIR:-/Users/thwoodle/Desktop/code}"

usage() {
  echo "Usage: $0 [--base DIR] <repo-name-query>" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --base)
      [[ $# -ge 2 ]] || usage
      base_dir="$2"
      shift 2
      ;;
    -*)
      usage
      ;;
    *)
      break
      ;;
  esac
done

[[ $# -eq 1 ]] || usage
query="$1"

base_dir="$(cd "$base_dir" && pwd)"

is_git_repo() {
  [[ -d "$1/.git" || -f "$1/.git" ]]
}

find_exact() {
  find "$base_dir" -mindepth 1 -maxdepth 3 -type d -name "$query" 2>/dev/null | sort -u
}

find_partial() {
  find "$base_dir" -mindepth 1 -maxdepth 3 -type d -iname "*$query*" 2>/dev/null | sort -u
}

emit_git_repos() {
  while IFS= read -r path; do
    [[ -n "$path" ]] || continue
    if is_git_repo "$path"; then
      printf '%s\n' "$path"
    fi
  done
}

exact_matches="$(find_exact | emit_git_repos || true)"
if [[ -n "$exact_matches" ]]; then
  printf '%s\n' "$exact_matches"
  exit 0
fi

partial_matches="$(find_partial | emit_git_repos || true)"
if [[ -n "$partial_matches" ]]; then
  printf '%s\n' "$partial_matches"
fi
