#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(git rev-parse --show-toplevel 2>/dev/null || true)"
base_dir="${LINKED_DEPENDENCIES_BASE_DIR:-/Users/thwoodle/Desktop/code}"

usage() {
  echo "Usage: $0 [--repo-root DIR] [--base DIR] <repo-name-or-path> [link-name]" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo-root)
      [[ $# -ge 2 ]] || usage
      repo_root="$2"
      shift 2
      ;;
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

[[ $# -ge 1 && $# -le 2 ]] || usage
input="$1"
link_name="${2:-}"

if [[ -z "$repo_root" ]]; then
  echo "Unable to resolve repo root" >&2
  exit 1
fi

repo_root="$(cd "$repo_root" && pwd)"
bash "$script_dir/ensure_dependencies_dir.sh" "$repo_root" >/dev/null
dependencies_dir="$repo_root/dependencies"

if [[ -d "$input" || -f "$input" ]]; then
  target_repo="$(cd "$input" && pwd)"
else
  matches_text="$(bash "$script_dir/find_repo.sh" --base "$base_dir" "$input" || true)"
  if [[ -z "$matches_text" ]]; then
    echo "No repository matches for: $input" >&2
    exit 1
  fi
  match_count="$(printf '%s\n' "$matches_text" | grep -c . || true)"
  if [[ "$match_count" -gt 1 ]]; then
    printf 'Multiple repository matches for %s:\n' "$input" >&2
    printf '%s\n' "$matches_text" >&2
    exit 1
  fi
  target_repo="$matches_text"
fi

if [[ ! -d "$target_repo" ]]; then
  echo "Target repository does not exist: $target_repo" >&2
  exit 1
fi
if [[ ! -d "$target_repo/.git" && ! -f "$target_repo/.git" ]]; then
  echo "Target is not a git repository: $target_repo" >&2
  exit 1
fi

if [[ -z "$link_name" ]]; then
  link_name="$(basename "$target_repo")"
fi

link_path="$dependencies_dir/$link_name"
target_rel="$(python3 - <<'PY' "$target_repo" "$dependencies_dir"
import os, sys
print(os.path.relpath(sys.argv[1], sys.argv[2]))
PY
)"

if [[ -L "$link_path" ]]; then
  existing_target="$(readlink "$link_path")"
  if [[ "$existing_target" == "$target_rel" ]]; then
    printf 'link_path=%s\n' "$link_path"
    printf 'target=%s\n' "$target_repo"
    printf 'status=already-linked\n'
    exit 0
  fi
  echo "Conflicting symlink exists at $link_path -> $existing_target" >&2
  exit 1
fi

if [[ -e "$link_path" ]]; then
  echo "Path already exists and is not a symlink: $link_path" >&2
  exit 1
fi

ln -s "$target_rel" "$link_path"
printf 'link_path=%s\n' "$link_path"
printf 'target=%s\n' "$target_repo"
printf 'status=linked\n'
