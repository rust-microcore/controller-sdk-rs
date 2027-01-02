# controller-sdk-rs — agent memo

> Russian version: [CLAUDE.ru.md](CLAUDE.ru.md)

Rust port of the Controller SDK. **Read the full project rules, the original
structure and the source of truth first in `specs/project.md`.** This is a short digest.

- **Public repository, written for outside users:** no personal names, no private
  relationships, no traces of private discussion in any file.
- **Bilingual docs:** every `.md` is a pair — `X.md` (English, authoritative) and
  `X.ru.md` (full Russian translation), cross-linked at the top; code comments,
  rustdoc, commit messages and error text are English only. (This rule holds for all
  four rust-microcore repositories.)
- **Order:** spec in `specs/` → approved → tests (they define the interface) →
  implementation. Tests and public signatures are not changed without the maintainer's explicit consent.
- **A bug gets a test first:** reproduce it with a failing test, then fix it; the test stays forever.
- **Only through the runtime:** logging, configuration, errors, gRPC, the bus, telemetry and
  shutdown come from `microcore-runtime`. The libraries it wraps are never added as
  dependencies here. If the runtime lacks something, it is added there first.
- **SDK order:** controller → auth → audit. This SDK depends on the runtime only; auth and audit depend on it.
- **Agent skills** (`.claude/skills/`): `spec-to-tests` (tests and interface),
  `tests-to-impl` (implementation), `rust-api` (API rules, what the linter catches).
- **Hooks install themselves** (`make hooks`, or any make target; run it when you start
  working in the repository). `pre-commit` — fast fmt+clippy; `pre-push` — the full
  `scripts/checks.sh` (like CI, with tests). Never commit or push with `--no-verify`.
- **Checks:** `make check`, pre-push and CI run the full `scripts/checks.sh`: bilingual
  docs, docs tone, crates wiring, fmt, clippy (`-D warnings`, pedantic), tests, docs, cargo-deny.
  Toolchain and cargo-deny versions are pinned (`rust-toolchain.toml`, CI). Warnings fail the build.
- **Done = the full run passed.** Red tests from `spec-to-tests` are committed locally
  in the branch; push after the implementation. After push watch CI; if it fails, fix it
  yourself. Tests and public signatures are not changed without the maintainer's consent.
- **`unsafe` is forbidden.** No crates are created before the spec is approved.
- **Do not write to `main`:** work in a `claude/…` branch via PR; the maintainer merges.

The spec→tests→code phases and the Claude Code hooks (`PreToolUse`/`Stop`/`SessionStart`),
what is exposed / what is hidden, the planned crate tree and test protection are in `specs/project.md`.
The hook boundaries can be bypassed through the shell; the hard backstop is CI.
