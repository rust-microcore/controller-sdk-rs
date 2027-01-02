#!/usr/bin/env bash
# Stop hook for Claude Code: when the agent wants to finish, runs the checks so it does
# not finish on red. Code phase — full scripts/checks.sh; tests phase —
# fast mode (red tests are intentional there). If nothing changed under crates/ — does not run.
# Loop guard: on a repeat stop (stop_hook_active) it lets through, so the
# agent can stop and ask the maintainer.
set -euo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || echo .)"
# shellcheck source=scripts/hooks/lib.sh
source scripts/hooks/lib.sh

input="$(cat)"
if printf '%s' "$input" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

# Changes under crates/ (working tree, index, new files)?
if git diff --quiet -- crates 2>/dev/null \
   && git diff --cached --quiet -- crates 2>/dev/null \
   && [ -z "$(git ls-files --others --exclude-standard -- crates 2>/dev/null)" ]; then
  exit 0
fi

# Phase: if any affected crate is still approved (tests phase) — fast mode.
fast=0
while read -r f; do
  [ -n "$f" ] || continue
  info="$(crate_for_path "$f")"
  [ -n "$info" ] || continue
  [ "$(spec_status "${info##*|}")" = "approved" ] && fast=1
# --untracked-files=all: without it git prints a new folder as one line (`crates/`), and
# the crate inside it is not recognized.
done < <(git status --porcelain --untracked-files=all -- crates | awk '{print $NF}')

if [ "$fast" = 1 ]; then
  scripts/checks.sh --fast || { echo "Fast checks failed (fmt/clippy). Fix them and finish again." >&2; exit 2; }
else
  scripts/checks.sh || { echo "The full run failed. Fix it and finish again. If you cannot — stop and ask the maintainer (on a repeat stop the hook will let through)." >&2; exit 2; }
fi
exit 0
