---
name: rust-api
description: A short checklist of public-API rules based on the official Rust API Guidelines. What our linter catches (verified), and what needs a human eye. Applies both to tests/signatures (spec-to-tests) and to the implementation (tests-to-impl).
---

> Russian version: [SKILL.ru.md](SKILL.ru.md)

# Public API rules (Rust API Guidelines)

Source (the official checklist): https://rust-lang.github.io/api-guidelines/checklist.html
This is a digest for this project. The full list is at the link.

## Caught by the linter (verified on our config) — fix until green
- Naming `snake_case`/`CamelCase`/`SCREAMING_SNAKE` (C-CASE; rustc).
- Correct `self` in conversions (C-CONV; clippy `wrong_self_convention`).
- `Debug` on public types (C-DEBUG; `missing_debug_implementations`, enabled in Cargo.toml).
- Documentation on public items (`missing_docs`, enabled).
- `ptr_arg`, needless casts and the rest from clippy `all` + `pedantic` (`-D warnings`).

Only these items are guaranteed to break the build. Everything below, the linter does NOT catch —
that is for review.

## Reviewed by eye — the linter won't catch it
- **C-GETTER**: getters without the `get_` prefix (no lint for this).
- **C-QUESTION-MARK**: `?` in examples, not `unwrap`/`panic`.
- **C-ITER**: iterators `iter`/`iter_mut`/`into_iter`.
- **C-COMMON-TRAITS**: where appropriate — `Clone`, `Eq`, `Hash`, `Default`, `PartialOrd`.
- **C-CONV-TRAITS**: conversions via `From`/`TryFrom`/`AsRef`, not custom methods.
- **C-NEWTYPE**: newtype type-safety instead of bare `bool`/`String`.
- **C-BUILDER**: a builder for complex construction.
- **C-GOOD-ERR**: meaningful error types (`Error`/`Display`, source via `source`).
- **C-SEND-SYNC**: `Send`/`Sync` types where possible; document it if not.
- **C-STRUCT-PRIVATE**: private struct fields, access via methods.
- **C-SEALED**: seal traits that must not be implemented from outside.
- **C-FAILURE**: document `# Errors`, `# Panics`, `# Safety`.
- **C-NO-OUT**: no out-parameters, return a value/tuple.

## Ours on top of the guidelines
- `unsafe` is forbidden (`unsafe_code = "forbid"`).
- What is exposed and what is hidden — as in the original, see `specs/project.md`.
- Public signatures are set by `spec-to-tests`; `tests-to-impl` does not change them.
