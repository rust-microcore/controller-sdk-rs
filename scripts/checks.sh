#!/usr/bin/env bash
# All checks in one place, without a second copy of the commands. Modes:
#   --fast            fast run for pre-commit: bilingual docs + fmt + clippy (no
#                     tests — under TDD the first agent commits still-red tests).
#   (no argument)     full run: bilingual docs + fmt + clippy + tests + docs + cargo-deny.
#                     Exactly what CI, pre-push and `make check` run.
set -euo pipefail

fast=0
for a in "$@"; do [ "$a" = "--fast" ] && fast=1; done

# Bilingual docs: every .md is a pair X.md (English, authoritative) + X.ru.md
# (Russian). Runs in both modes, so the hook and CI enforce it even before any
# crate exists. Checks: the pair exists, both link to each other, and the
# heading and code-fence counts match (code blocks are identical across a pair).
echo "==> docs (bilingual pairs)"
docs_bad=0
while IFS= read -r f; do
  case "$f" in *.ru.md) continue ;; esac   # checked via its English primary
  ru="${f%.md}.ru.md"
  base_en="$(basename "$f")"
  base_ru="$(basename "$ru")"
  if [ ! -f "$ru" ]; then
    echo "   missing translation: $f has no $ru" >&2; docs_bad=1; continue
  fi
  grep -qF "$base_ru" "$f"  || { echo "   $f has no link to $base_ru" >&2; docs_bad=1; }
  grep -qF "$base_en" "$ru" || { echo "   $ru has no link back to $base_en" >&2; docs_bad=1; }
  h_en=$(grep -cE '^#' "$f"  || true); h_ru=$(grep -cE '^#' "$ru"  || true)
  [ "$h_en" = "$h_ru" ] || { echo "   $f / $ru heading count differs ($h_en vs $h_ru)" >&2; docs_bad=1; }
  c_en=$(grep -cE '^```' "$f" || true); c_ru=$(grep -cE '^```' "$ru" || true)
  [ "$c_en" = "$c_ru" ] || { echo "   $f / $ru code-fence count differs ($c_en vs $c_ru)" >&2; docs_bad=1; }
done < <(git ls-files '*.md')
while IFS= read -r f; do
  en="${f%.ru.md}.md"
  [ -f "$en" ] || { echo "   orphan translation: $f has no $en" >&2; docs_bad=1; }
done < <(git ls-files '*.ru.md')
[ "$docs_bad" = 0 ] || { echo "bilingual docs check failed" >&2; exit 1; }
echo "OK (bilingual docs)"

# Public repo: docs address the reader, not a person. No second-person or
# correspondence phrasing in the committed docs.
echo "==> docs tone (no second-person address)"
if git ls-files '*.md' | xargs grep -nEi 'you decide|my choice|you asked|решаешь ты|мой выбор|ты просил' 2>/dev/null; then
  echo "docs tone check failed: use Decisions/recommended, not a personal address" >&2
  exit 1
fi
echo "OK (docs tone)"

# find, not a glob crates/*/Cargo.toml: crates also live at nested paths
# (config/env, db/postgres, transport/grpc), which a glob would miss.
manifests="$(find crates -name Cargo.toml 2>/dev/null || true)"
if [ -z "$manifests" ]; then
  echo "crates/ is empty — crates appear once the spec is approved. Crate checks skipped."
  exit 0
fi

# A crate outside `members` is silently skipped by --workspace, and a crate without
# `[lints] workspace = true` is built without the strict lints. Both must fail here.
echo "==> crates (workspace members, shared lints)"
members="$(cargo metadata --no-deps --format-version 1 | python3 -I -c '
import json, os, sys
for p in json.load(sys.stdin)["packages"]:
    print(os.path.relpath(os.path.realpath(p["manifest_path"]), os.path.realpath(".")))')"
crates_bad=0
while IFS= read -r m; do
  grep -qxF "$m" <<<"$members" \
    || { echo "   $m is not in the workspace: add it to members in the root Cargo.toml" >&2; crates_bad=1; }
  awk '/^\[/ { in_lints = ($0 ~ /^\[lints\]/) } in_lints && /^workspace *= *true/ { ok = 1 } END { exit !ok }' "$m" \
    || { echo "   $m does not inherit the shared lints: add [lints] workspace = true" >&2; crates_bad=1; }
done <<<"$manifests"
[ "$crates_bad" = 0 ] || { echo "crates check failed" >&2; exit 1; }
echo "OK (crates)"

echo "==> rustfmt"
cargo fmt --all --check

echo "==> clippy (pedantic, -D warnings)"
cargo clippy --workspace --all-targets --all-features -- -D warnings

if [ "$fast" = 1 ]; then
  echo "OK (fast: tests, docs and cargo-deny run on pre-push and in CI)"
  exit 0
fi

echo "==> tests"
cargo test --workspace --all-features

echo "==> docs (-D warnings)"
RUSTDOCFLAGS="-D warnings" cargo doc --workspace --no-deps --all-features

echo "==> cargo-deny"
if ! command -v cargo-deny >/dev/null 2>&1; then
  echo "cargo-deny is not installed. Install: cargo install --locked cargo-deny@0.22.3" >&2
  exit 1
fi
cargo deny check

echo "OK"
