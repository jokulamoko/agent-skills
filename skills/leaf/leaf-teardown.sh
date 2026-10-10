#!/usr/bin/env bash
# Tear down a leaf worktree — the inverse of leaf-setup.sh. Drops the branch database and removes
# the worktree, discarding any uncommitted work in it. The branch is kept, with its recorded base,
# so the leaf can be re-attached later with leaf-setup.sh.
#
#   leaf-teardown.sh <worktree-path>     e.g. leaf-teardown.sh ~/code/app/.worktrees/checkout-retry
#
# Destructive by design: the caller has already decided the work is landed or abandoned. Invoked by
# lgtm-land.sh after landing, and by Claude Code's WorktreeRemove hook (worktree-remove-hook.sh).
#
# Idempotent: a worktree that is already gone exits 0, so a teardown that ran elsewhere never
# blocks a later caller.

set -euo pipefail

log() { echo "leaf-teardown: $*" >&2; }
die() { echo "leaf-teardown: error: $*" >&2; exit 1; }
has_target() { make -C "$1" -n "$2" >/dev/null 2>&1; }

worktree_dir="${1:-}"
[ -n "$worktree_dir" ] || die "usage: leaf-teardown.sh <worktree-path>"

# leaf-setup.sh places every leaf at <main_root>/.worktrees/<slug>. Refusing any other shape keeps a
# bad path away from the main checkout and from worktrees this script did not make.
case "$worktree_dir" in
  /*/.worktrees/*) main_root="${worktree_dir%/.worktrees/*}" ;;
  *) die "$worktree_dir is not a leaf worktree (expected /<repo>/.worktrees/<slug>)" ;;
esac
git -C "$main_root" rev-parse --git-dir >/dev/null 2>&1 || die "$main_root is not a git repository"

# `worktree list` is the only authority on what $worktree_dir is (see leaf-setup.sh).
registered_ref=$(git -C "$main_root" worktree list --porcelain | awk -v d="worktree $worktree_dir" '
  $0 == d { found = 1; next }
  found && /^branch / { sub(/^branch /, ""); print; exit }
  found && $0 == "detached" { print "detached"; exit }
  found && /^worktree / { exit }')

if [ -z "$registered_ref" ]; then
  [ -e "$worktree_dir" ] && die "$worktree_dir exists but is not a registered worktree — refusing to delete it"
  log "nothing at $worktree_dir — already torn down"
  exit 0
fi
[ -d "$worktree_dir" ] || die "$worktree_dir is registered but missing from disk, so its database cannot be dropped from it.
  Drop it by hand, then: git -C $main_root worktree prune"

# Database first, while the worktree still holds the project's make targets. A failed drop stops
# here with the worktree intact, rather than leaking a database nothing points at any more.
if [ "$registered_ref" != detached ] && has_target "$worktree_dir" db.drop; then
  branch="${registered_ref#refs/heads/}"
  log "dropping database branch via 'make db.drop branch=$branch'"
  make -C "$worktree_dir" db.drop "branch=$branch" >&2
else
  log "no db.drop target — skipping database teardown (leaks a branch database if this project provisions one)"
fi

log "removing worktree $worktree_dir (branch kept)"
git -C "$main_root" worktree remove --force "$worktree_dir" >&2

log "done"
