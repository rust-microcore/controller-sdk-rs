---
name: spec-to-tests
description: From a crate spec (specs/<crate>.md with Gherkin scenarios), writes Rust tests and sets the crate's public interface — signatures without bodies, so the crate compiles but the tests fail. Expected values are taken from the behaviour of the original (Microcore, Go). Does not write the implementation.
---

> Russian version: [SKILL.ru.md](SKILL.ru.md)

# spec-to-tests

You write **tests and the interface**, not the implementation. The tests define first how
the crate is used; the implementation comes later under that interface.

## Input
- `specs/<crate>.md` — one page: why the crate exists, what it can do, the public interface,
  what it does not do, scenarios in Gherkin.
- The crate's original in Microcore (Go), linked in `specs/project.md` — **only as a source of
  expected values** (what the result should be). The test code itself is in Rust, not a port of Go.

## What you do
1. Declare the crate's public interface: types and function signatures **without bodies**
   (`todo!()` / `unimplemented!()`), so the crate compiles.
2. For each spec scenario — a test in `<crate>/tests/`, not in `#[cfg(test)]` (the
   test lock covers only that folder). The test name = the essence of the scenario. Boundaries and errors go in separate tests.
3. Take expected values from the behaviour of the original (Microcore, Go) (run Go where possible),
   not from guesses. The tests must **fail** on `todo!()` (RED) — that is correct.
4. Tests are deterministic and independent, with no shared mutable state.

## Rules
- No implementation — only tests and signatures.
- Names and signatures — per `.claude/skills/rust-api/SKILL.md`.
- Do not edit the spec. If it is ambiguous — a short list of questions to the maintainer and stop.
- Document public items (`missing_docs` — a warning, breaks the build).
