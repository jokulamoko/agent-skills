#!/usr/bin/env bash
# WorktreeRemove hook — the pair of worktree-create-hook.sh. Claude Code calls this when it removes a
# worktree that hook created: deleting a session in agent view, or leaving a worktree session and
# choosing to remove it. Claude Code knows only the path, never the branch database, so the
# teardown is ours; leaf-teardown.sh does it.
#
# Contract: {"hook_event_name":"WorktreeRemove","worktree_path":"<abs path>"} on stdin. Exit 0 means
# removed, so it must only happen once the directory is gone. On a non-zero exit with the directory
# still there, Claude Code keeps the session and quotes our stderr in agent view.
#
# No dirty-work check here: Claude Code confirms before running this on a worktree with changes.

set -euo pipefail

worktree_path=$(jq -er '.worktree_path')
exec "$(dirname "${BASH_SOURCE[0]}")/leaf-teardown.sh" "$worktree_path"
