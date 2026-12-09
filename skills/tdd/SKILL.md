---
name: tdd
description: Guide agentic software development with contract-first Test-Driven Development (Red-Green-Refactor) across unit, component, integration, end-to-end, and golden tests. Use when implementing a feature, fixing a bug, or changing behavior, or when the user asks for TDD or test-first development.
---

# TDD

Build every feature and behavior change through a strict **Red -> Green -> Refactor** loop. Always start by writing tests that encode the desired **contract between logical components**, never by writing production code first. This discipline applies equally to **unit, component, integration, E2E, and golden** tests.

## 1. Define the contract before writing tests

Before touching production code or test files, identify the logical components involved and the contract between them:

- **Inputs and preconditions**: accepted arguments, payloads, events, or UI interactions.
- **Outputs and postconditions**: return values, rendered states, emitted events, persisted records, or exit codes.
- **Failure modes**: explicit errors, rejected states, or boundary validations.
- **Invariants**: ordering, idempotency, concurrency guarantees, or resource limits.

Choose the test level(s) that verify the contract most directly. For multi-component features, combine an **outer loop** (integration, E2E, or golden test covering the feature boundary) with **inner loops** (unit or component tests driving each logical component's contract). Keep tests focused on observable behavior across boundaries rather than private implementation details.

## 2. Run the Red -> Green -> Refactor loop

Work in small, vertical slices. Complete one full cycle before starting the next slice.

### Red — Write and run the failing test

1. Write the smallest test for the next slice of the desired contract.
2. Run the relevant test command and **observe the failure**.
3. Confirm it fails for the right reason—the missing behavior or unmet contract assertion—not because of a broken test harness, missing fixture, or syntax typo in the test itself.
   - If a new test passes immediately, stop: either the behavior already exists or the test is not exercising the contract.
   - If a golden test has no baseline yet, author the expected output from the specification (or inspect and verify the initial diff carefully) so the baseline represents the intended contract, not accidental behavior.

### Green — Make it pass with minimal code

1. Write the simplest production code that satisfies the failing test while keeping all existing tests green.
2. Re-run the tests and confirm the suite passes.
3. Do not weaken, skip, or rewrite a contract test just to make it pass; fix the implementation instead (unless you uncovered a genuine requirement ambiguity that the user confirms).
4. Resist adding speculative abstractions, extra branches, or unrequested features not yet demanded by a failing test.

### Refactor — Improve structure while green

1. Refactor only when all tests are green.
2. Remove duplication, clarify names (invoke the `semantic-software-vocabulary` skill when introducing or renaming domain concepts), or tighten module boundaries (invoke `kaizen` or `modular-thinking` when appropriate).
3. Keep refactoring separate from behavior changes: if you need new behavior, finish the refactor, verify green, and start a new Red phase.
4. Re-run the tests after refactoring to confirm behavior is preserved.

## 3. Apply the cycle across all test levels

TDD is not limited to unit tests. Use the same Red -> Green -> Refactor discipline at every level:

| Test level | Contract verified | Red in practice | Agentic guardrail |
| --- | --- | --- | --- |
| **Unit** | Pure logic, domain rules, transformations, state transitions | Call the function/type with contract inputs; assert output or explicit error | Do not mock collaborators that are trivial value types; test behavior, not call sequences |
| **Component** | A module, UI component, or service slice with controlled boundaries | Render or invoke the component against its public props, ports, or events | Stub only external boundaries; assert observable outputs, events, or DOM/state changes |
| **Integration** | Collaboration across real boundaries (DB, HTTP, filesystem, queues) | Exercise the boundary with real or containerized dependencies; assert persisted/wire outcome | Keep fixtures isolated and deterministic; clean up state between runs |
| **E2E** | Full user or system journey across deployed/wired components | Drive the real entry point (CLI, API, browser); assert end-state and side effects | Keep E2E scenarios focused on critical journeys; push edge-case permutations down to unit/component |
| **Golden** | Exact structured output, serialization, AST, prompt, or rendered snapshot | Compare actual output against an intentional, spec-verified golden artifact | Never blindly regenerate or auto-approve golden files to turn Red into Green; inspect every diff |

## 4. Bug fixes and existing code

- **Bug fixes**: Write a failing regression test that reproduces the bug at the narrowest responsible contract layer (**Red**), fix the defect (**Green**), and clean up if needed (**Refactor**).
- **Untested existing code**: Before changing behavior, write characterization/contract tests around the affected boundary to lock existing behavior, verify they pass, and then proceed with Red -> Green -> Refactor for the new requirement.

## 5. Agentic guardrails

- **Never write production code before a failing test exists** for that behavior.
- **Never skip running the Red phase** or assume a test fails without executing it.
- **Never couple tests to private internals** so tightly that refactoring breaks tests without a contract change.
- **Never end a task with failing, skipped, or disabled tests**, or without re-running the suite after the final refactor.

## 6. Report

When finishing a TDD task, briefly summarize:

1. The contract slices and test levels used (unit, component, integration, E2E, golden).
2. The Red -> Green -> Refactor progression observed (including the commands run and final passing result).
