> Russian version: [template.ru.md](template.ru.md)

# <crate> — spec (draft)

> Status: draft
> Draft. Implementation begins once the spec is approved. Length — one page.
> Statuses: draft → approved (set by the maintainer once the spec is approved) → tests-ready
> (after the tests are committed). The hooks read this line — see specs/project.md.

## Purpose
<one or two sentences: which task the crate covers>

## What it does
- <capability>
- <capability>

## Public interface (sketch)
<key types and functions — how the crate is used; signatures, not implementation>

## What it does not do
- <responsibility boundary>

## Hidden / exposed
<what is hidden behind our API, what is exposed (as in the original,
see specs/project.md)>

## Scenarios (Gherkin)
```gherkin
Feature: <name>

  Scenario: <essence>
    Given <initial state>
    When <action>
    Then <expected result>
```

> Expected values in the tests are taken from the behavior of the original (Microcore, Go).
