> Russian version: [project.ru.md](project.ru.md)

# controller-sdk-rs — project (read this first)

A port of the Controller SDK from Go to Rust. The goal is for the original's
structure to be recognizable in the port (the original — Microcore, Go,
https://github.com/go-microcore/controller-sdk): the same folders and names, the same
contract; differences only where Rust convention requires them. This is the root
spec: rules and structure live here, with no duplication. `CLAUDE.md` points here;
`controller-sdk.md` covers what the SDK does.

**Scope.** Only the runtime and the SDKs are ported, so that services written in Rust
run on Microcore infrastructure. The original's services (auth, controller, audit and
others) stay in Go and are not rewritten.

## Source of truth
- Original repository: https://github.com/go-microcore/controller-sdk
- Tag `v1.0.0-rc.6`, commit `4daf0214ba523f928b12adbf3f86a52c9f26ef0f` (13 Dec 2026).
- **If the spec diverges from the original's code, the code is authoritative.**
- What the original itself is built on (its `go.mod`): `runtime v1.0.0-beta.2`, `controller-contract v1.2.0`, `controller-service v1.0.0-rc.6`.

## The original structure next to the planned one
A Go folder → a crate at the same path under `crates/`. Only the package name uses a
hyphen. Nested Go folders → modules inside the crate, with the same names. The tree is
a plan: no crates exist yet, they appear once the spec is approved.

```
controller-sdk-rs/crates/
  client/worker/         microcore-controller-sdk-client-worker
  context/               microcore-controller-sdk-context
  grpc/interceptor/      microcore-controller-sdk-grpc-interceptor
  messaging/middleware/  microcore-controller-sdk-messaging-middleware
  controller-sdk/        microcore-controller-sdk   (umbrella)
```

| Go folder | Crate (path) | Modules inside |
|---|---|---|
| `client/worker` | `crates/client/worker` | — |
| `context` | `crates/context` | — |
| `grpc/interceptor` | `crates/grpc/interceptor` | `methods` |
| `messaging/middleware` | `crates/messaging/middleware` | — |
| — (the module as a whole) | `crates/controller-sdk` | re-export + features |

## Dependencies between the SDKs
```
runtime-rs <- controller-sdk-rs <- auth-sdk-rs <- audit-sdk-rs
```
As in the original: controller needs only the runtime, auth needs controller, audit needs
both auth and controller. This SDK is the first in the chain.

## Where things live here
- `specs/` — specs: **`project.md` (this one, first)**, `controller-sdk.md` (the SDK as a
  whole), `template.md` (template), later one per crate.
- `.claude/skills/` — agent skills: `spec-to-tests`, `tests-to-impl`, `rust-api`.
- `crates/` — SDK crates (created once the spec is approved; absent for now).
- `CLAUDE.md` — a short note for the agent, leads here.
- `scripts/checks.sh`, `Makefile`, `.github/workflows/ci.yml`, `deny.toml`, `rustfmt.toml` — checks.

## Rules
- **Order:** spec → spec approved (approved) → tests (which set the interface) →
  implementation. `spec-to-tests` writes the tests, `tests-to-impl` the
  implementation; tests and public signatures are not changed without the
  maintainer's explicit agreement.
- **A bug gets a test first:** a failing test that reproduces it, then the fix; the
  test stays forever.
- **Only through the runtime:** logging, configuration, errors, gRPC, the bus,
  telemetry and shutdown come from `microcore-runtime`
  (https://github.com/rust-microcore/runtime-rs). The libraries it wraps are never
  added as dependencies here, so a library can be swapped in one place. If the
  runtime lacks something, it is added there first. A library for a task the runtime
  does not cover is named in the crate spec.
- **Contracts as they are:** messages and `.proto` are the original's, unchanged, so
  the SDK talks to the original services. Details and traps are in the runtime's
  `specs/contracts.md`.
- **What is exposed:** the same parts as in the original. The bus library stays hidden
  behind the runtime.
- **Strict checks:** `make check` (fmt, clippy pedantic `-D warnings`, tests, docs,
  cargo-deny); the same in CI on every PR. `unsafe` is forbidden.
- **Leave main alone:** work in `claude/…` branches via PRs, the maintainer merges.

## Phases and hooks (spec → tests → code)
`specs/controller-sdk.md` describes the whole SDK; it also serves as the spec of the umbrella
crate `crates/controller-sdk`. Every other crate has its own `specs/<crate>.md`, with `/` in the
path replaced by `-`. A crate's status is the `Status:` line in its spec:
- **draft** (or no spec) — files in `crates/<crate>` may not be edited.
- **approved** — set by the maintainer once the spec is approved; tests and signatures with `todo!()`
  are allowed (the test phase). The agent does not set approved itself.
- **tests-ready** — set once the tests are committed in a separate commit; code may be
  written, the tests (`<crate>/tests/`) are locked.

Spec, tests and code go in separate commits, so the code can be reverted without
them. The boundaries are held by Claude Code hooks (`.claude/settings.json`):
`PreToolUse` — the status gate (a folder under `crates/` that is not in the planned tree
is refused too); `Stop` — the "done" checks (code phase — the full
`scripts/checks.sh`; test phase — the quick one, since the tests are red on purpose;
it does not run when there are no changes in `crates/`; on a second stop it lets go,
so approval can be requested). The git hooks (pre-commit/pre-push) are installed by
`SessionStart` and by any make target. Keep tests in `<crate>/tests/`: the file hook
cannot tell tests in `src` under `#[cfg(test)]` apart from code.

A new crate is added to `members` in the root `Cargo.toml` and carries
`[lints] workspace = true`; `scripts/checks.sh` fails if either is missing.

## Test protection
`PreToolUse` stops the implementer from editing tests in the code phase, and the git
hooks and CI run the full pass. This can be bypassed through the shell
(`--no-verify`, running cargo/git outside Claude Code, editing with another tool).
The hard backstop is CI on the PR.
