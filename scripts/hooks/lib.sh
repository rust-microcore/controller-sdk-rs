#!/usr/bin/env bash
# Shared functions for Claude Code hooks. Sourced with: source scripts/hooks/lib.sh

# Settings of this repository. The rest of scripts/hooks is the same in every
# rust-microcore repository.
# List of crates (directories relative to crates/), as in specs/project.md.
CRATES="client/worker context grpc/interceptor messaging/middleware controller-sdk"
# The one crate that may hold documentation before its spec is approved (together with
# a .docs-only marker in it). Empty — no such exception here.
DOCS_ONLY_CRATE=""

# crate_for_path PATH -> prints "crates/<dir>|specs/<spec>.md" for a path under
# a known crate, otherwise nothing. Example, for the crate a/b: .../crates/a/b/src/lib.rs
# -> crates/a/b|specs/a-b.md
crate_for_path() {
  local p="$1"
  case "$p" in
    *"/crates/"*) p="${p##*/crates/}" ;;
    crates/*) p="${p#crates/}" ;;
    *) return 0 ;;
  esac
  local c
  for c in $CRATES; do
    case "$p" in
      "$c"/*|"$c") printf 'crates/%s|specs/%s.md' "$c" "$(printf '%s' "$c" | tr / -)"; return 0 ;;
    esac
  done
  return 0
}

# spec_status SPECFILE -> draft | approved | tests-ready | absent
spec_status() {
  local f="$1"
  [ -f "$f" ] || { echo absent; return; }
  # Match the status label exactly — the spec may carry a Russian or an English label
  # (grep -i does not fold Cyrillic case in a byte locale); the draft/approved/tests-ready values are ASCII.
  local s
  s="$(grep -oE '(Статус|Status):[[:space:]]*(draft|approved|tests-ready)' "$f" \
        | head -1 | grep -oE '(draft|approved|tests-ready)' | head -1)"
  echo "${s:-draft}"
}
