---
name: idiomatic-code
description: Write, change, or review code so it reads as idiomatic for the project, its frameworks, and its language, in that order. Detects the languages, versions, frameworks, tooling, and conventions the codebase already uses, reuses language- or framework-specific skills the user has installed, and falls back to its own version-stamped idiom references, refreshing them from release notes and the toolchain when the project is newer and building an idiom card for stacks they do not cover. Use for any development step that produces or reviews code (features, fixes, refactors, tests, reviews), or when the user asks for idiomatic code; not for prose, documentation-only changes, or architecture decisions.
---

# Idiomatic code

Code is idiomatic when a maintainer of this project would have written it the same way. That depends on three layers, and the closer layer wins: the **project** (its conventions, configuration, and established patterns), the **frameworks** it builds on, and the **language** at the version the project targets. Your own habits, and idioms from other languages, come last. A Go handler written like a Java service, or a Kotlin class written like Java, is correct and still wrong for the project.

Work through the steps below before writing code in a stack you have not profiled in this session, and keep the profile for the rest of it.

## 1. Detect the stack

Run `scripts/detect-stack.sh [path]` from this skill's directory, pointing it at the repository or the package you are about to change. It prints, without editing anything:

- the languages by file count;
- manifests and lockfiles (`package.json`, `go.mod`, `pyproject.toml`, `Cargo.toml`, `pubspec.yaml`, `build.gradle.kts`, `pom.xml`, `Package.swift`, `*.csproj`, `Gemfile`, `composer.json`, `mix.exs`, ...);
- version pins (language and runtime versions, editions, SDK constraints, toolchains);
- formatter, linter, type-checker, and test configuration;
- instruction files for contributors and agents (`AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `.editorconfig`, ADRs, style guides).

If the script cannot run, collect the same facts by reading those files. Then read the manifests to name the **frameworks and key libraries** from the dependencies (for example `react`, `next`, `@nestjs/core`, `django`, `fastapi`, `spring-boot`, `flutter_bloc`, `gin`, `axum`), and the **exact versions** that gate which idioms apply.

In a monorepo or a polyglot repository, profile the package that owns the file you are changing. Each package can have its own language version, framework, and rules.

## 2. Learn the project's conventions

The configuration tells you the enforced rules; the code tells you everything else. Read:

1. The instruction files from step 1. Explicit project rules override every idiom in this skill.
2. Two or three **exemplars**: recent, maintained files of the same kind as the one you are writing (a sibling handler, component, repository, migration, or test) in the same package. Prefer files touched recently (`git log` on the directory) over legacy ones.
3. The tests next to those exemplars.

Write down a short convention profile, covering only what the evidence shows:

- **Structure**: where this kind of file lives, how it is named, what it exports, how modules depend on each other.
- **Errors**: exceptions, result types, error values, error wrapping, where errors are logged versus returned.
- **Data and types**: immutability, value objects, DTOs versus domain types, nullability, validation at the boundary.
- **Dependencies**: constructor injection, a DI container, framework providers, module-level singletons, how configuration reaches code.
- **Concurrency and I/O**: async/await, coroutines, goroutines, streams, reactive types; cancellation and timeouts.
- **State management** in UI code (hooks, stores, BLoC, ViewModels, signals) and data fetching.
- **Libraries already chosen** for HTTP, logging, validation, dates, serialization, testing, and mocking. Reuse them; never add a second library for a job one already does.
- **Tests**: framework, naming, fixtures and builders, mocking style, assertion library.
- **Style details** the formatter does not settle: import order, early returns, function size, comment density.

When patterns conflict, follow the one used by the most recently maintained code near your change and say which you chose. A pattern that appears once in legacy code is not a convention.

## 3. Reuse installed skills

The user may have skills specific to the stack you detected, such as Go style skills, a React or Flutter skill, or an SDK usage skill. They usually go deeper than this skill's references.

1. Check the skills your harness already lists for this session; match their names and descriptions against the detected languages, frameworks, and libraries.
2. If your harness does not list them, run `scripts/find-skills.sh <keyword>...` with the language, framework, and library names (for example `go golang gin` or `dart flutter bloc`). It searches the usual skill directories of the project and the user's home and prints each match's name, description, and path.
3. Invoke every matching skill that applies to the task, or read its `SKILL.md` when your harness cannot invoke it. Prefer the narrowest match: a skill for error handling in Go beats a general Go skill for an error-handling change.

Installed skills sit between the project and the generic idioms: they override `references/` in this skill, and the project's own rules and conventions override them. If an installed skill contradicts the project's configuration, follow the project and mention the conflict.

Also invoke the user's cross-cutting skills when they apply, such as `semantic-software-vocabulary` for new names and `tdd` when the user works test-first. Do not stop to look for skills that do not exist; this skill is enough on its own.

## 4. Load the idiom references, and check they are current

When no installed skill covers a layer, or to fill gaps it leaves, read only what you need, in this order:

1. Saved notes for the detected stack in `~/.agents/idiomatic-code/idioms/<stack>.md` (for example `dart.md`, `flutter.md`), if they exist. They hold idioms learned in earlier sessions, each with a version, a source, and a date.
2. `references/language-idioms.md`: one section per language, with version gates and the habits from other languages that most often leak in.
3. `references/framework-idioms.md`: one section per common framework.

These references, the saved notes, and installed skills are snapshots, and a release newer than them may have a more idiomatic form. Each reference section states the version it is **verified through**. Before relying on one, compare that version with the project's, as `references/refreshing-idioms.md` describes:

- **The project is newer than the section, a tool reports a deprecation, or recent project code uses a form the section does not know:** refresh the section for the constructs the task touches. Ask the project's toolchain first (`dart fix --dry-run`, `ruff check --select UP`, `cargo clippy`, framework codemods in dry-run, and similar), then read the release notes and migration guides for the versions in the gap. `scripts/find-package-docs.sh <package>...` finds the changelog and guides of the exact dependency version the project resolved, without network access.
- **No section and no installed skill covers the language or framework:** build a short idiom card from the project's code, the package's own docs, and the official documentation, using the template in `references/refreshing-idioms.md`, and work from it as from a reference section.

Refresh once per stack in a session, and only for what the task needs. Never write code that needs a version newer than the one the project targets, and never present an unverified memory of a release as fact.

## 5. Write the code

Resolve every choice with this precedence, and stop at the first layer that answers it:

1. The user's explicit request for this task.
2. The project's explicit rules: instruction files and formatter, linter, and type-checker configuration.
3. The project's established patterns from the exemplars.
4. Installed skills for the framework, then for the language.
5. Framework idioms, then language idioms: a refreshed idiom or a saved note that matches the project's version first, then this skill's references.

Within layers 4 and 5, evidence that matches the project's version beats evidence written for an older one, whatever its source.

Rules while writing:

- **Mirror an exemplar.** Start from the closest maintained file of the same kind and follow its shape: file layout, naming, error handling, dependency wiring, and test style.
- **Respect the version.** Use features the project's language and framework versions support, and nothing newer. Within that range, prefer the current idiom over a deprecated one, unless the surrounding code consistently uses the older form and the change would only add a second style.
- **Use the platform.** Prefer the standard library and the framework's built-in mechanism (its router, validation, DI, ORM, configuration, logging) and the libraries the project already depends on over hand-rolled code or a new dependency.
- **Do not translate from another language.** Check the "habits that leak in" list for the target language in `references/language-idioms.md` before you finish.
- **Do not copy defects.** A pattern that is a bug, a security risk, or deprecated by the framework is not a convention to follow. Fix it only within the task's scope; otherwise, write the new code correctly and mention the old pattern.
- **Stay in scope.** Make the code you write or change idiomatic. Do not restyle untouched code, and never mix a style change with a behavior change in the same edit.

## 6. Verify

1. Run the project's formatter, linter, and type checker on the files you changed, with the project's own commands (package scripts, `Makefile`, task runner, or CI configuration). Fix what they report in your code; do not reformat files you did not touch.
2. Run the tests related to your change.
3. Review your diff against the convention profile and the leak list. Ask of every new construct: would a maintainer of this project recognize it as theirs? If a tool, skill, or step could not run, say so.

## Reviewing code

When asked to review for idiomatic use, run steps 1 to 4, then report each finding with its location, the layer it breaks (project, framework, or language), the evidence (a config rule, an exemplar file, an installed skill, or a reference section), and a concrete rewrite. Order findings by impact: correctness and safety idioms first (resource cleanup, error handling, concurrency, null safety), then consistency with the project, then style the tools do not enforce. Leave out anything the formatter already fixes.

## Report

When you finish writing code, mention briefly:

- the stack profile you used (language and version, frameworks, the package you profiled);
- the exemplars and installed skills that shaped the code;
- any choice where the project's convention and the general idiom diverged, and which one you followed;
- any reference you found stale or any stack you built a card for, with the sources, and anything you could not verify;
- the checks you ran and their result.

When you refreshed an idiom or built a card, save it as notes in `~/.agents/idiomatic-code/idioms/` without asking, as `references/refreshing-idioms.md` describes, and list in the report each file you created or changed. These notes are what keeps the next session from repeating the research.
