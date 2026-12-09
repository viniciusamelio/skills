# viniciusamelio-skills

## 0.6.0

### Minor Changes

- [#12](https://github.com/viniciusamelio/skills/pull/12) [`cfb6c93`](https://github.com/viniciusamelio/skills/commit/cfb6c93fd3fdf8a44731a3e439b9dcf8a3b33d89) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Add the `idiomatic-code` skill, which detects a project's languages, versions, frameworks, tooling, and conventions, reuses installed language and framework skills, and writes or reviews code that is idiomatic for the project, then the framework, then the language. Its references state the version each section was verified through; when the project is newer, or a stack is not covered, the skill learns the current idiom from the toolchain, the installed package docs, and release notes, and saves it as notes for later sessions.

- [#12](https://github.com/viniciusamelio/skills/pull/12) [`cfb6c93`](https://github.com/viniciusamelio/skills/commit/cfb6c93fd3fdf8a44731a3e439b9dcf8a3b33d89) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Add the `tdd` skill for contract-first Red-Green-Refactor development across unit, component, integration, E2E, and golden tests.

### Patch Changes

- [#10](https://github.com/viniciusamelio/skills/pull/10) [`3fac870`](https://github.com/viniciusamelio/skills/commit/3fac870ab87bd337658c92303807266be633b0fb) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Rework the modular-thinking plan review page so it leads with the decisions the reviewer must make, shows one short row per change, and moves evidence into a collapsed appendix.

## 0.5.0

### Minor Changes

- [#7](https://github.com/viniciusamelio/skills/pull/7) [`ea27fd7`](https://github.com/viniciusamelio/skills/commit/ea27fd7facf37d2667f30adf47dcd5e0a5b59104) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Add `my-voice`, a skill that writes in the user's own voice. `setup` chooses a formal or an informal tone, collects samples of the user's messages and speech, and saves them with a derived style profile in `~/.agents/my-voice/`, where every agent on the machine can read them. `express` drafts a text from those samples, waits for the user's approval, and then delivers it to the target: a Slack message, an email, a PR comment, a GitHub issue, or similar.

- [#9](https://github.com/viniciusamelio/skills/pull/9) [`2660bca`](https://github.com/viniciusamelio/skills/commit/2660bcad7155a841b451d40440f47be5db426227) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Add `semantic-software-vocabulary`, a skill with naming conventions for code elements. It replaces generic or inconsistent names (`_state`, `data`, `manager`) with precise, intention-revealing words from the project's domain, per kind of element, while respecting the language's and the project's conventions.

### Patch Changes

- [#9](https://github.com/viniciusamelio/skills/pull/9) [`2660bca`](https://github.com/viniciusamelio/skills/commit/2660bcad7155a841b451d40440f47be5db426227) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - `kaizen`, `pr-agent`, and `modular-thinking` now point to the `semantic-software-vocabulary` skill when they introduce, review, or define names in code.

## 0.4.0

### Minor Changes

- [#5](https://github.com/viniciusamelio/skills/pull/5) [`5e800d1`](https://github.com/viniciusamelio/skills/commit/5e800d1066db9f2c7be11403415edb393a69919b) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Add `ui-prototype`, a skill that prototypes the front end of a user flow in two gated stages: a grayscale mid-fi with defined blocks, hierarchy, surface tones, real key copy, annotations, and side-by-side variants for open decisions, then, only after the user approves it, a hi-fi built on the project's design system, with accessibility and handoff documentation. It offers the prototyping apps the agent can reach (Figma, Paper, Pencil, OpenPencil, Penpot, and similar) and always a self-contained HTML file, which becomes the handoff document.

## 0.3.0

### Minor Changes

- [#3](https://github.com/viniciusamelio/skills/pull/3) [`b0373e1`](https://github.com/viniciusamelio/skills/commit/b0373e195d4d44c59bb3858b62d050da17819ea3) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Add `pr-agent`, a skill that runs PR-Agent's `describe`, `review`, `improve`, and `ask` tools inside the agent, with no hosted bot or model API key. It reads whole files at the PR's head commit instead of compressed diffs, scores every code suggestion in a second pass and drops the weak ones, fills the repository's PR template, and publishes to the PR only when asked, updating its own earlier comments instead of duplicating them.

- [#3](https://github.com/viniciusamelio/skills/pull/3) [`b0373e1`](https://github.com/viniciusamelio/skills/commit/b0373e195d4d44c59bb3858b62d050da17819ea3) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - `modular-thinking`: the visual plan is now a static, responsive document that can be attached to an issue or pull request. A new `scripts/render-diagrams.mjs` pre-renders its Mermaid diagrams into inline SVG, fails on diagrams that do not parse, and warns about diagrams too wide for narrow screens. Long text, paths, tables, and diagrams no longer widen the page, and the browser-only review controls are gone; tracing, filtering, and navigation remain as extras when scripts run.

## 0.2.0

### Minor Changes

- [#1](https://github.com/viniciusamelio/skills/pull/1) [`49d02c5`](https://github.com/viniciusamelio/skills/commit/49d02c55e2d9ef634873b55085d1d5a143cf6a98) Thanks [@viniciusamelio](https://github.com/viniciusamelio)! - Add `modular-thinking`, a skill that analyzes a feature or a whole project through DDD bounded contexts and vertical slices. It recommends where new work belongs within the existing architecture, and only restructures code when asked to migrate, protecting every step with migrated, characterization, or test-first tests. Before asking for confirmation, it presents the plan as a temporary HTML page with diagrams of every change, its reasons, and its internal and external sources.
