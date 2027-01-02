#!/usr/bin/env bash
# Enables the project's git hooks via core.hooksPath. Idempotent; does not touch other hooks.
# Invoked automatically from SessionStart (Claude Code) and from any make target.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

current="$(git config --local --get core.hooksPath || true)"
if [ "$current" = ".githooks" ]; then
  exit 0
fi
if [ -n "$current" ]; then
  echo "core.hooksPath is already set ($current) — leaving it alone." >&2
  echo "To enable our hooks manually: git config core.hooksPath .githooks" >&2
  exit 0
fi

# The hooks directory of the shared .git. --git-common-dir gives the main .git even from a
# worktree (where .git is a file): a relative `.git` in a normal clone, an absolute path in a
# worktree — in both cases it points at the real classic hooks,
# regardless of core.hooksPath.
hooks_dir="$(git rev-parse --git-common-dir)/hooks"
if [ -e "$hooks_dir/pre-commit" ] || [ -e "$hooks_dir/pre-push" ]; then
  echo "$hooks_dir already has its own hooks — leaving them alone." >&2
  echo "To enable our hooks manually: git config core.hooksPath .githooks" >&2
  exit 0
fi

git config core.hooksPath .githooks
echo "Project hooks enabled: pre-commit (fmt+clippy) and pre-push (full run, like CI)."
