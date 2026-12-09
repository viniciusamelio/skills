# Language idioms

One section per language. Read only the section for the language you are writing. Each section lists the version gates to check first, the idioms to follow, the habits from other languages that most often leak in, and the tools that enforce the idiom. The **Verified through** line names the newest version the section was checked against: when the project targets a newer version, follow `refreshing-idioms.md` before relying on the section. The project's configuration and established code override everything here.

## Contents

- [TypeScript and JavaScript](#typescript-and-javascript)
- [Python](#python)
- [Go](#go)
- [Rust](#rust)
- [Java](#java)
- [Kotlin](#kotlin)
- [Swift](#swift)
- [Dart](#dart)
- [C#](#c)
- [Ruby](#ruby)
- [PHP](#php)
- [Elixir](#elixir)

## TypeScript and JavaScript

**Version gates.** `tsconfig.json` (`target`, `module`, `moduleResolution`, `strict`, `noUncheckedIndexedAccess`, `verbatimModuleSyntax`), `package.json` (`"type": "module"`, `engines.node`), and the runtime (Node, Deno, Bun, browser). ES modules versus CommonJS decides `import`/`export` versus `require`. `satisfies` needs TS 4.9, decorators without `experimentalDecorators` need TS 5.0, `using` needs TS 5.2 and a runtime that supports it.

**Verified through:** TypeScript 5.8, ECMAScript 2025, Node.js 24.

**Idioms.**

- `const` by default, `let` only when reassigned, never `var`. Arrow functions for callbacks; function declarations where the project uses them for top-level functions.
- Model data with `type` or `interface` as the project does; union types and discriminated unions (`{ kind: "paid"; ... } | { kind: "refunded"; ... }`) instead of class hierarchies and boolean flags; exhaustive `switch` with a `never` check.
- Narrow types instead of casting. Avoid `any`; use `unknown` at untrusted boundaries and validate it (with the schema library the project already uses, such as zod, valibot, or io-ts). No non-null assertions (`!`) to silence the compiler.
- `async`/`await` over raw promise chains; `Promise.all` or `Promise.allSettled` for independent work; never an `async` callback inside `forEach`.
- Optional chaining (`?.`) and nullish coalescing (`??`) instead of `&&` chains and `||` defaults that swallow `0` and `""`.
- Array methods (`map`, `filter`, `reduce` when it stays readable, `flatMap`, `some`, `find`) for transformations; `for...of` when there are side effects or early exits. Spread and destructuring for immutable updates.
- Named exports unless the project or framework expects default exports (Next.js pages, some config files).
- `readonly`, `as const`, and `Readonly<T>` where the project models immutability.

**Habits that leak in.** Java-style classes with getters and setters for plain data; `I` prefixes on interfaces (unless the project uses them); enums where a string-literal union fits (check the project); `null` and `undefined` used interchangeably; manual `for (let i = 0; ...)` loops for mapping; throwing strings instead of `Error` subclasses; mutating function arguments.

**Tools.** ESLint (`typescript-eslint`), Biome, or oxlint; Prettier or Biome for formatting; `tsc --noEmit` for types.

## Python

**Version gates.** `requires-python` in `pyproject.toml`, `.python-version`, or the CI matrix. `match` needs 3.10, `X | Y` type unions at runtime need 3.10, `Self` and `ExceptionGroup` need 3.11, the `type` statement and PEP 695 generics (`def first[T](items: list[T]) -> T`) need 3.12. Built-in generics (`list[int]`) need 3.9, or `from __future__ import annotations` earlier.

**Verified through:** Python 3.13.

**Idioms.**

- PEP 8 names: `snake_case` functions and variables, `PascalCase` classes, `UPPER_SNAKE` constants, a leading underscore for internals. Type hints on public functions when the project type-checks.
- Comprehensions and generator expressions for simple transformations; `enumerate`, `zip`, `itertools`, and unpacking instead of index arithmetic.
- `with` for every resource (files, locks, connections, transactions); `pathlib.Path` over `os.path` string handling; f-strings for formatting, but `logger.info("%s", value)` lazy formatting in logging calls.
- EAFP: try the operation and catch the specific exception, instead of checking first. Never a bare `except:`; re-raise with `raise ... from error`.
- `dataclasses` (with `frozen=True`, `slots=True` when appropriate), `NamedTuple`, `TypedDict`, `Enum`, or the project's pydantic or attrs models for structured data, instead of dicts passed around.
- Truthiness checks (`if items:`) for containers; `is None` for `None`; never `== True`.
- Module-level functions are fine; not everything needs a class. Use `@property` instead of `get_x()` methods.
- Never a mutable default argument (`def f(items=[])`); use `None` and create inside.
- `async def` only when the project's stack is async (asyncio, FastAPI, aiohttp); never call blocking I/O inside it.

**Habits that leak in.** Java-style getters and setters; `camelCase`; `for i in range(len(items))`; classes holding only static methods; checking types with `type(x) == ...` instead of `isinstance` or protocols; returning error codes instead of raising; deep inheritance trees where composition or a `Protocol` fits.

**Tools.** Ruff (lint and format), Black, isort, mypy or pyright, pytest.

## Go

**Version gates.** The `go` and `toolchain` directives in `go.mod`. Generics need 1.18; `any` replaces `interface{}` from 1.18; `errors.Join` and multi-`%w` need 1.20; `log/slog`, `slices`, `maps`, and the built-in `min`/`max`/`clear` need 1.21; per-iteration loop variables and `for i := range n` need 1.22; range-over-func iterators need 1.23; generic type aliases need 1.24; `sync.WaitGroup.Go` needs 1.25.

**Verified through:** Go 1.25.

**Idioms.**

- `gofmt`/`goimports` formatting; `MixedCaps`, never underscores; short names in small scopes (`r`, `w`, `ctx`, `i`), descriptive names in larger ones; acronyms keep their case (`userID`, `HTTPClient`). Package names are short, lowercase, singular, and do not repeat in identifiers (`user.New`, not `user.NewUser` when it reads well).
- Errors are values: return `error` last, check it immediately, handle or wrap once with context (`fmt.Errorf("load invoice %s: %w", id, err)`), and compare with `errors.Is`/`errors.As`. Do not both log and return the same error. Panic only for programmer errors.
- Indent the error path, keep the happy path at the left margin; early returns instead of `else` after `return`.
- Accept interfaces, return concrete types. Define small interfaces where they are consumed, not next to the implementation. No interface for a single implementation unless a test or boundary needs it.
- `context.Context` is the first parameter of any function that does I/O or may block; never stored in a struct.
- The zero value should be useful; constructors (`NewX`) only when needed; functional options for many optional settings.
- `defer` for cleanup right after acquiring the resource.
- Goroutines always have an owner and a way to stop; use `errgroup`, `sync.WaitGroup`, and channels; share memory by communicating, or protect it with a mutex next to the fields it guards.
- Table-driven tests with `t.Run` subtests and `t.Helper()` in helpers; `got`/`want` naming.

**Habits that leak in.** Getters named `GetX` (use `X`); Java-style layered packages (`services`, `models`, `utils`) instead of packages by responsibility; exceptions simulated with `panic`/`recover`; `interface{}` everywhere instead of concrete types or generics; constructors that return interfaces; deep embedding to imitate inheritance; a `this`/`self` receiver name (use one or two letters of the type).

**Tools.** `gofmt`, `goimports`, `go vet`, golangci-lint (staticcheck, revive, errcheck), `go test -race`.

## Rust

**Version gates.** `edition` and `rust-version` in `Cargo.toml`, `rust-toolchain.toml`. Let-else needs 1.65, GATs 1.65, `async fn` in traits 1.75, edition 2024 changes `impl Trait` captures and `unsafe extern`.

**Verified through:** Rust 1.88, edition 2024.

**Idioms.**

- Ownership first: borrow (`&T`, `&mut T`) by default, take ownership only when storing or consuming. Accept `&str`, `&[T]`, and `impl AsRef<...>`/`impl Into<...>` instead of `&String` and `&Vec<T>`.
- `Result` and `?` for recoverable errors; `thiserror` for library error enums and `anyhow` (or the project's choice) for applications. `unwrap`/`expect` only in tests, examples, or with an invariant stated in `expect("...")`.
- `Option` combinators (`map`, `and_then`, `ok_or_else`, `unwrap_or_default`) and `if let`/`let else`/`match` instead of null checks.
- Iterators and adapters over index loops; `collect` into the target type.
- Enums with data for state; exhaustive `match`. Newtypes for domain values.
- Derive common traits (`Debug`, `Clone`, `PartialEq`, `Default`) when they make sense; implement `From`, `Display`, `TryFrom`, `FromStr` instead of ad hoc conversion methods.
- Builders for many optional fields; RAII and `Drop` for cleanup.
- Async with the project's runtime (Tokio is most common); never block inside async code.

**Habits that leak in.** Cloning to escape the borrow checker; `Rc<RefCell<T>>` graphs that mirror object-oriented designs; trait objects where generics or enums fit; getters and setters on plain structs; `String` everywhere instead of borrowed slices; returning `Option` for errors that need a reason.

**Tools.** `rustfmt`, `cargo clippy` (treat warnings seriously), `cargo test`.

## Java

**Version gates.** `<java.version>`/`maven.compiler.release`, Gradle `toolchain`/`sourceCompatibility`. `var` needs 10; switch expressions 14; text blocks 15; records 16; sealed classes 17; pattern matching for `switch` and record patterns 21; virtual threads 21; unnamed variables `_` 22.

**Verified through:** Java 25.

**Idioms.**

- Records for immutable data carriers; sealed interfaces with records for closed hierarchies, consumed with pattern-matching `switch` (21+).
- Immutability by default: `final` fields, `List.of`/`Map.of`, defensive copies at boundaries.
- `Optional` only as a return type for absent values, never as a field or parameter; never `Optional.get()` without a check.
- Streams for declarative transformations that stay readable; plain loops when there are side effects or checked exceptions.
- try-with-resources for every `AutoCloseable`. Specific exceptions; unchecked exceptions for programming errors and the project's choice for domain failures.
- Constructor injection with `final` fields (no field injection).
- `java.time` for dates; `BigDecimal` for money; `Objects.requireNonNull` at boundaries.
- Use the project's Lombok or records consistently; do not mix.

**Habits that leak in.** Pre-Java 8 style on a modern version (anonymous classes instead of lambdas, manual null checks everywhere, `Date`); getters and setters for every field by reflex; `instanceof` plus cast where pattern matching is available; returning `null` collections instead of empty ones.

**Tools.** Checkstyle, Spotless, PMD, SpotBugs, Error Prone, JUnit 5, AssertJ.

## Kotlin

**Version gates.** The Kotlin plugin version, `jvmToolchain`, and the coroutines version. `data object` needs 1.9, the K2 compiler 2.0, guard conditions in `when` 2.2.

**Verified through:** Kotlin 2.2.

**Idioms.**

- `val` over `var`; read-only collections (`List`, `Map`) in APIs and mutable ones kept private.
- Null safety: nullable types only where absence is meaningful; `?.`, `?:`, `let`, and smart casts instead of `!!`.
- `data class` for values; `sealed interface`/`sealed class` with exhaustive `when` for state and results; `enum class` for fixed sets; `@JvmInline value class` for typed IDs.
- Expression bodies (`fun total() = items.sumOf { it.price }`), `when` as an expression, `if` as an expression.
- Named and default arguments instead of overloads and builders.
- Extension functions for focused helpers instead of `Utils` objects; top-level functions instead of companion-object statics.
- Scope functions (`apply`, `also`, `let`, `run`, `with`) only when they make the code clearer; never nested.
- Coroutines with structured concurrency: `suspend` functions, `coroutineScope`, the framework's scope (`viewModelScope`, `lifecycleScope`), `Flow`/`StateFlow` for streams; never `GlobalScope`; inject dispatchers.
- `require`, `check`, and `error` for preconditions.

**Habits that leak in.** Java written in Kotlin syntax: getters and setters, `!!` everywhere, static utility classes, builders where named arguments suffice, `if (x != null) x.foo()` instead of `x?.foo()`, `ArrayList()` instead of `mutableListOf()`, Java streams instead of Kotlin collection functions.

**Tools.** ktlint or Spotless, detekt, Android Lint, the Kotlin compiler's warnings.

## Swift

**Version gates.** `swift-tools-version` in `Package.swift` or the Xcode project's Swift version and deployment targets. `async`/`await` and actors need 5.5; `if`/`switch` expressions 5.9; macros and `@Observable` (iOS 17) 5.9; Swift 6 strict concurrency (`Sendable`, data-race safety); typed throws 6.0; Swift Testing with Xcode 16.

**Verified through:** Swift 6.1.

**Idioms.**

- Value types (`struct`, `enum`) by default; `final class` when identity or reference semantics matter.
- Optionals handled with `guard let`, `if let`, `??`, and optional chaining; no force unwrap except for invariants with a clear message.
- `guard` for early exits; enums with associated values and exhaustive `switch`.
- Protocol-oriented design with protocol extensions; `some` for opaque types and `any` for existentials, chosen deliberately.
- `async`/`await`, `Task`, task groups, and actors over completion handlers and manual `DispatchQueue` work in new code; `@MainActor` for UI state.
- `let` over `var`; argument labels that read as English at the call site (Swift API Design Guidelines); `lowerCamelCase` for everything but types.
- Errors with `throws` and `do`/`catch`, and `Result` only at callback boundaries.

**Habits that leak in.** Objective-C patterns (`NSObject` subclasses without need, delegates where closures or async fit), classes for plain data, Java-style `getX()` methods, `!` everywhere, stringly typed identifiers instead of enums.

**Tools.** SwiftLint, SwiftFormat or `swift-format`, the compiler's concurrency checks.

## Dart

**Version gates.** `environment.sdk` (and `flutter`) in `pubspec.yaml`. Sound null safety needs 2.12; records, patterns, `switch` expressions, sealed and `final`/`base`/`interface` class modifiers need 3.0; extension types 3.3; wildcard variables 3.7; dot shorthands 3.10.

**Verified through:** Dart 3.10.

**Idioms.**

- Effective Dart: `lowerCamelCase` members, `UpperCamelCase` types, `lowercase_with_underscores` files and packages, a leading underscore for library privacy.
- `final` locals and fields by default; `const` constructors and literals wherever possible (this matters for Flutter rebuilds).
- Null safety without `!`: prefer flow analysis, `?.`, `??`, `??=`, and `late` only for truly deferred initialization.
- Sealed classes with `switch` expressions and patterns for states and results (3.0+); records for small multiple returns.
- Named parameters with `required` for constructors with more than a couple of arguments; initializing formals (`this.name`); no `new`.
- Collection literals with `if`, `for`, and spread elements instead of imperative building; `whereType`, `map`, `fold`.
- `async`/`await` with `Future` and `Stream`; never fire-and-forget a future without `unawaited` (and a reason).
- Getters for computed properties instead of `getX()` methods.
- Follow the project's error model (exceptions, or a result type such as `Either`/`Result` when the project uses one).

**Habits that leak in.** Java-style getters and setters; `new` keywords; `dynamic` where a type is known; `!` to silence null safety; type-checking with `runtimeType ==`; classes for namespaces of static functions (use top-level functions).

**Tools.** `dart format`, `dart analyze` with `analysis_options.yaml` (`lints`, `flutter_lints`, or `very_good_analysis`), `dart fix`.

## C#

**Version gates.** `<TargetFramework>`, `<LangVersion>`, `<Nullable>`, `<ImplicitUsings>`. Nullable reference types need C# 8; records and init-only setters 9; file-scoped namespaces and global usings 10; required members and raw strings 11; primary constructors for classes and collection expressions 12.

**Verified through:** C# 13, .NET 9.

**Idioms.**

- `PascalCase` for types, methods, and properties; `camelCase` locals; `_camelCase` private fields (check `.editorconfig`).
- Nullable reference types honored: no `!` to silence warnings; guard clauses with `ArgumentNullException.ThrowIfNull`.
- Records for immutable data; properties instead of fields in public APIs; `init` and `required` for construction.
- `async`/`await` all the way with `Task`, an `Async` suffix, and `CancellationToken` parameters; never `.Result` or `.Wait()`; `ConfigureAwait(false)` in libraries if the project does.
- `using` declarations for disposables; LINQ for queries that stay readable; pattern matching (`is`, `switch` expressions).
- Dependency injection through constructors with `Microsoft.Extensions.DependencyInjection`; options pattern for configuration; `ILogger<T>` with message templates, not interpolated strings.

**Habits that leak in.** Java-style getter and setter methods; `I`-less interface names (the C# convention is the `I` prefix); blocking on async code; catching `Exception` broadly; `string` concatenation in logs.

**Tools.** `dotnet format`, Roslyn analyzers, `.editorconfig`, StyleCop.

## Ruby

**Version gates.** `.ruby-version`, the `ruby` line in `Gemfile`. Pattern matching is stable from 3.0; endless methods 3.0; hash shorthand `{x:, y:}` 3.1; `Data` 3.2.

**Verified through:** Ruby 3.4.

**Idioms.**

- Two-space indentation, `snake_case` methods and variables, `CamelCase` classes, predicate methods ending in `?`, dangerous ones in `!`.
- Enumerable methods (`each`, `map`, `select`, `reject`, `each_with_object`, `sum`) instead of `for` loops and index counters.
- Guard clauses and modifier `if`/`unless`; `unless` without `else`.
- Implicit returns; keyword arguments for options; blocks and `yield` for resource handling.
- Duck typing over type checks; small objects; modules for mixins.
- `# frozen_string_literal: true` if the project uses it.

**Habits that leak in.** Explicit `return` everywhere, `for` loops, Java-style getters (`get_name`; use `attr_reader`), checking `.nil?` chains instead of safe navigation (`&.`), deep class hierarchies.

**Tools.** RuboCop (and `rubocop-rails`, `rubocop-rspec`), Standard.

## PHP

**Version gates.** The `php` constraint in `composer.json`. Union types and named arguments need 8.0, `match` 8.0, constructor property promotion 8.0, enums and `readonly` properties 8.1, `readonly` classes 8.2, typed class constants 8.3, property hooks 8.4.

**Verified through:** PHP 8.4.

**Idioms.**

- `declare(strict_types=1);` if the project uses it; PSR-12 or PER coding style; PSR-4 autoloading with one class per file.
- Full type declarations on parameters, returns, and properties; enums instead of class constants for fixed sets; `readonly` value objects.
- Constructor property promotion and constructor injection; the framework container instead of `new` for services.
- `match` instead of `switch` for value mapping; null-safe operator (`?->`) and `??`.
- Exceptions for errors; never `@` error suppression.

**Habits that leak in.** Arrays as ad hoc objects passed everywhere; untyped code on a modern PHP; global functions and `global` state; mixing HTML and logic outside templates.

**Tools.** PHP-CS-Fixer or PHP_CodeSniffer, PHPStan or Psalm, Pint in Laravel projects.

## Elixir

**Version gates.** `elixir:` in `mix.exs` and the OTP version. The built-in type system checks evolve from 1.17 onwards.

**Verified through:** Elixir 1.18.

**Idioms.**

- Pattern matching in function heads and `case`; multiple function clauses instead of conditionals; guards.
- The pipe operator for data transformations, starting with a value, not a function call.
- `{:ok, value}` / `{:error, reason}` tuples, composed with `with`; functions ending in `!` raise.
- Immutability and recursion or `Enum`/`Stream` instead of loops; processes, GenServers, and supervisors for state and concurrency.
- Contexts as the public API of a domain in Phoenix projects.

**Habits that leak in.** Defensive `if` checks instead of pattern matching; using processes as objects; deeply nested `case` instead of `with`.

**Tools.** `mix format`, Credo, Dialyzer.
