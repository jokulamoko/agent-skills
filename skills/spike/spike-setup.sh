#!/usr/bin/env bash
# Provision a spike directory. Invoked by the /spike skill (step 4).
#
#   spike-setup.sh <topic> [--gitignore]     e.g. spike-setup.sh parquet-r2-streaming
#
# Creates <main-checkout>/.spikes/<topic>/<YYYY-MM-DD>/ and prints its absolute path to
# stdout; progress goes to stderr so callers can capture the path cleanly.
#
# Why the main checkout: resolved via the git common dir, so a spike started inside a
# worktree still lands centrally and survives that worktree's teardown.
#
# Why info/exclude: `.spikes` is ignored in <common-dir>/info/exclude, not .gitignore —
# editing .gitignore would dirty main with a tracked change. It covers every worktree.
# Pass --gitignore only when the ignore should be shared with the team.
#
# Idempotent: a same-day rerun on the same topic reuses the folder. The commit SHA, branch
# and dirty-state are written to COMMIT on first creation, so the report can cite exactly
# what the spike ran against rather than re-deriving it later.

set -euo pipefail

log() { echo "spike-setup: $*" >&2; }
die() { echo "spike-setup: error: $*" >&2; exit 1; }

topic=""
use_gitignore=false
for arg in "$@"; do
  case "$arg" in
    --gitignore) use_gitignore=true ;;
    -*) die "unknown flag: $arg" ;;
    *) [ -z "$topic" ] || die "one topic only (got '$topic' and '$arg')"; topic="$arg" ;;
  esac
done
[ -n "$topic" ] || die "usage: spike-setup.sh <topic> [--gitignore]  (e.g. parquet-r2-streaming)"
[[ "$topic" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "topic must be a lowercase kebab slug, got '$topic'"

git rev-parse --git-dir >/dev/null 2>&1 || die "not inside a git repository"

common_dir=$(cd "$(git rev-parse --git-common-dir)" && pwd)
main_root=$(dirname "$common_dir")

if ! git -C "$main_root" check-ignore -q .spikes; then
  if [ "$use_gitignore" = true ]; then
    printf '.spikes\n' >> "$main_root/.gitignore"
    log "added .spikes to .gitignore (tracked change — commit it)"
  else
    mkdir -p "$common_dir/info"
    printf '.spikes\n' >> "$common_dir/info/exclude"
    log "added .spikes to $common_dir/info/exclude"
  fi
fi

dir="$main_root/.spikes/$topic/$(date +%F)"
if [ -d "$dir" ]; then
  log "reusing $dir"
else
  mkdir -p "$dir/data"
  {
    echo "sha:    $(git -C "$main_root" rev-parse HEAD)"
    echo "branch: $(git -C "$main_root" rev-parse --abbrev-ref HEAD)"
    echo "dirty:  $(git -C "$main_root" status --porcelain | wc -l | tr -d ' ') files"
  } > "$dir/COMMIT"
  log "created $dir"
fi

echo "$dir"
