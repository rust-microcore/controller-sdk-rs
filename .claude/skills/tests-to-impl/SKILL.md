---
name: tests-to-impl
description: Writes the crate implementation under a ready interface and failing tests until they pass. The tests and public signatures must not be changed without the maintainer's explicit consent.
---

> Russian version: [SKILL.ru.md](SKILL.ru.md)

# tests-to-impl

You write the **implementation**. The interface and tests already exist (written by `spec-to-tests`).

## Input
- A crate with a public interface (signatures) and failing tests (RED).

## What you do
1. Write the minimal implementation under the existing signatures, until all tests
   pass (GREEN).
2. Refactor, keeping the tests green.
3. Run `make check` (the full run, like CI). The work is NOT done until it is green.
4. Commit red tests locally in the branch; push — after the implementation (pre-push and CI
   won't let them through). After push, watch CI: if it fails, dig in and fix it yourself, without waiting for the maintainer.

## Hard rule
- **Do not touch the tests or the public signatures.** If a test seems wrong or the
  interface is missing something — **stop**, state the problem to the maintainer and wait for
  their explicit yes. Without that — not a line in the tests and not a single change to a public signature.
- Change only function bodies and private details.
- A bug found later gets a test that reproduces it and fails **first**, as a separate commit, then the fix; that test stays forever.
- `unsafe` is forbidden. Every `#[allow(...)]` — with `reason = "…"`.
