#!/usr/bin/env bash
# PreToolUse hook for Claude Code (Edit|Write|MultiEdit): enforces the spec->tests->code cycle.
# Based on a crate's spec status, decides whether its files may be edited.
#   absent|draft   — not allowed (the maintainer approves the spec first);
#   approved       — tests and signatures allowed (tests phase);
#   tests-ready    — code allowed, tests in <crate>/tests/ are locked (code phase).
# Limitation: a file-level hook cannot tell tests in src under #[cfg(test)] from code —
# keep tests in <crate>/tests/ (see specs/project.md).
set -euo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || echo .)"
# shellcheck source=scripts/hooks/lib.sh
source scripts/hooks/lib.sh

input="$(cat)"
path="$(printf '%s' "$input" | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
[ -n "$path" ] || exit 0

info="$(crate_for_path "$path")"

deny() {
  local reason
  reason="$(printf '%s' "$1" | python3 -I -c 'import json,sys; print(json.dumps(sys.stdin.read()))')"
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":%s}}\n' "$reason"
  exit 0
}

if [ -z "$info" ]; then
  # Inside this repository's crates/, but not a planned crate: new crates go through the spec.
  case "$path" in
    "$PWD"/crates/*|crates/*)
      deny "$path is not in a planned crate. Add the crate to specs/project.md and to CRATES in scripts/hooks/lib.sh with the maintainer's agreement first." ;;
  esac
  exit 0   # not under crates/ — do not interfere
fi
cratedir="${info%%|*}"
spec="${info##*|}"

# Narrow exception — only the crate named in DOCS_ONLY_CRATE (documentation and
# re-exports, not implementation). The name is set in lib.sh so that a .docs-only
# marker in another crate cannot disable the gate. Remove the marker — the gate turns back on.
if [ -n "$DOCS_ONLY_CRATE" ] && [ "$cratedir" = "crates/$DOCS_ONLY_CRATE" ] && [ -f "$cratedir/.docs-only" ]; then
  exit 0
fi

status="$(spec_status "$spec")"
case "$status" in
  absent|draft)
    deny "Spec $spec is not approved (status: $status). Editing $cratedir is not allowed yet. Next: the maintainer sets approved in the spec, then tests and signatures are written." ;;
  approved)
    exit 0 ;;  # tests phase: tests + signatures with todo!()
  tests-ready)
    case "$path" in
      */tests/*) deny "Code phase (tests-ready): tests in $cratedir/tests/ are locked. Change the implementation, not the tests. Editing tests is allowed only with the maintainer's explicit agreement." ;;
    esac
    exit 0 ;;  # code phase: implementation
esac
exit 0
