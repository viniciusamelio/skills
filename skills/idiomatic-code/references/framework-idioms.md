# Framework idioms

One section per framework. Read only the sections for the frameworks the project depends on, after the section for its language in `language-idioms.md`. Check the framework's major version in the manifest first: many idioms below changed between majors, and the project's established patterns override everything here. When the project is newer than a section's **Verified through** line, or the framework has no section, follow `refreshing-idioms.md`.

## Contents

- Front end: [React](#react), [Next.js](#nextjs), [Vue](#vue), [Angular](#angular), [Svelte and SvelteKit](#svelte-and-sveltekit)
- Node.js back end: [Express and Fastify](#express-and-fastify), [NestJS](#nestjs)
- Python: [Django](#django), [FastAPI](#fastapi), [Flask](#flask)
- JVM: [Spring Boot](#spring-boot), [Android with Jetpack Compose](#android-with-jetpack-compose)
- Mobile: [Flutter](#flutter), [SwiftUI](#swiftui), [React Native](#react-native)
- Others: [ASP.NET Core](#aspnet-core), [Ruby on Rails](#ruby-on-rails), [Laravel](#laravel), [Go HTTP services](#go-http-services), [Phoenix](#phoenix)

## React

**Gates.** React 18 adds automatic batching, transitions, and `useId`; React 19 adds Actions, `useActionState`, `useOptimistic`, `use`, `ref` as a prop (no `forwardRef`), and the React Compiler (which makes most manual memoization unnecessary when enabled).

**Verified through:** React 19.

- Function components and hooks only; components are pure functions of props and state.
- Derive values during render instead of copying props into state or syncing with `useEffect`. Effects are for synchronizing with external systems, not for data flow or event handling.
- Keep state as local as possible and lift it only when shared; use the project's store (Redux Toolkit, Zustand, Jotai, context) for global state, and its data library (TanStack Query, SWR, RTK Query) for server state instead of `useEffect` + `fetch`.
- Stable, unique `key`s from data, never array indexes for lists that change.
- Custom hooks (`useX`) to extract reusable stateful logic; follow the rules of hooks.
- Memoize (`useMemo`, `useCallback`, `memo`) only for a measured problem or when the project does so consistently; not when the React Compiler is on.
- Controlled inputs, or the project's form library (React Hook Form, Formik).

## Next.js

**Gates.** The App Router (`app/`) versus the Pages Router (`pages/`): follow the one the project uses, and never mix patterns within a route tree. Next 15 makes `params`, `searchParams`, `cookies()`, and `headers()` asynchronous, and stops caching `fetch` and GET route handlers by default.

**Verified through:** Next.js 15.

- App Router: Server Components by default; add `"use client"` only at the leaves that need interactivity or browser APIs. Fetch data in Server Components, close to where it is used.
- Mutations through Server Actions (`"use server"`) or route handlers (`route.ts`), following the project; revalidate with `revalidatePath` or `revalidateTag`.
- Use the file conventions (`layout`, `page`, `loading`, `error`, `not-found`, route groups) instead of hand-rolled equivalents; `next/link`, `next/image`, `next/font`, and the `metadata` API.
- Keep secrets in server-only modules (`import "server-only"`); only `NEXT_PUBLIC_` variables reach the client.

## Vue

**Gates.** Vue 3 with the Composition API and `<script setup>` is the modern default; Vue 2 and the Options API in older projects. Pinia replaced Vuex.

**Verified through:** Vue 3.5.

- Follow the API style the project uses. In `<script setup>`: `ref` for primitives, `reactive` for objects when the project prefers it, `computed` for derived state, `watch` only for side effects.
- `defineProps` and `defineEmits` with types; props down, events up; `v-model` with `defineModel` (3.4+).
- Composables (`useX`) for reusable logic; Pinia stores for shared state.
- `v-for` always with `:key`; never `v-if` and `v-for` on the same element.
- Single-file components named in `PascalCase` with multi-word names.

## Angular

**Gates.** Standalone components are the default from 17; the built-in control flow (`@if`, `@for`, `@switch`) from 17; signals from 16 and signal inputs and `model()` from 17.1; zoneless change detection from 18 (experimental) to 20 (stable).

**Verified through:** Angular 20.

- Standalone components, directives, and pipes instead of `NgModule`s in new code, if the project has migrated.
- Signals (`signal`, `computed`, `effect`, `input()`, `output()`) for component state where the project uses them; RxJS for event streams and async composition, with the `async` pipe or `toSignal` instead of manual subscriptions.
- `inject()` or constructor injection as the project does; `providedIn: 'root'` services.
- `OnPush` change detection; `@for` with `track`; typed reactive forms.
- Smart (container) and presentational components; no logic in templates beyond simple bindings.

## Svelte and SvelteKit

**Gates.** Svelte 5 replaces `let` reactivity, `$:`, and stores in components with runes (`$state`, `$derived`, `$effect`, `$props`); follow the version the project uses.

**Verified through:** Svelte 5, SvelteKit 2.

- Runes in Svelte 5 code; `$derived` for computed values, `$effect` only for side effects.
- SvelteKit: `+page.ts`/`+page.server.ts` `load` functions for data, form actions for mutations, `+server.ts` for endpoints; server-only code in `$lib/server`.

## Express and Fastify

**Verified through:** Express 5, Fastify 5.

- Thin route handlers that parse and validate input, call a service, and map the result to a response; business logic outside the handler.
- Validate input at the boundary with the project's schema library (zod, Joi, Fastify's JSON Schema/TypeBox).
- Centralized error handling: an error middleware in Express (Express 5 forwards rejected promises; Express 4 needs a wrapper or `express-async-errors`), `setErrorHandler` in Fastify.
- Fastify: plugins and encapsulation, decorators, hooks, and schemas for serialization; do not port Express middleware habits.
- Configuration from the environment, read once and validated at startup.

## NestJS

**Verified through:** NestJS 11.

- Modules per feature; controllers for transport, providers (services) for logic, injected through constructors.
- DTO classes with `class-validator` and the global `ValidationPipe`, or the project's zod pipe.
- Guards for authorization, interceptors for cross-cutting concerns, pipes for transformation, exception filters for error mapping; throw Nest's HTTP exceptions or domain errors mapped by a filter.
- `ConfigModule` for configuration; the project's ORM module (TypeORM, Prisma, MikroORM) through its repository pattern.

## Django

**Verified through:** Django 5.2.

- Fat models and managers or a service layer, as the project does; thin views.
- The ORM idiomatically: querysets are lazy, use `select_related`/`prefetch_related` to avoid N+1, `F` and `Q` expressions, `update()`/`bulk_create()` for batches, `get_object_or_404` in views.
- Forms or DRF serializers for validation; class-based views or function views as the project does; DRF viewsets and routers in DRF projects.
- Migrations generated with `makemigrations` and reviewed; never edit applied migrations.
- Settings from the environment; `transaction.atomic` for multi-step writes; signals sparingly.

## FastAPI

**Verified through:** FastAPI 0.115, Pydantic 2.11.

- Pydantic models (v2: `model_validate`, `model_dump`, `ConfigDict`) for request and response schemas, with `response_model` or return annotations.
- Dependencies (`Depends`, and `Annotated[..., Depends(...)]`) for database sessions, authentication, and settings; `pydantic-settings` for configuration.
- `APIRouter` per feature; `async def` endpoints only with async libraries, `def` endpoints for blocking ones (FastAPI runs them in a thread pool).
- `HTTPException` or exception handlers for error mapping; lifespan handlers instead of `on_event` startup hooks.

## Flask

**Verified through:** Flask 3.1.

- Application factory (`create_app`) and blueprints per feature; extensions initialized with `init_app`.
- Configuration through `app.config` from objects or the environment; `g` and the application context for request-scoped resources.
- Validation with the project's library (marshmallow, pydantic, WTForms); error handlers registered on the app or blueprint.

## Spring Boot

**Gates.** Spring Boot 3 requires Java 17 and moved from `javax.*` to `jakarta.*`.

**Verified through:** Spring Boot 3.5.

- Constructor injection with `final` fields (a single constructor needs no `@Autowired`); no field injection.
- Layers as the project defines them, commonly `@RestController` -> `@Service` -> repository; DTOs at the boundary, entities inside.
- Spring Data repositories with derived queries or `@Query`; `@Transactional` on service methods, read-only where it applies; beware of N+1 with lazy associations.
- Bean Validation (`@Valid`, `@NotNull`, ...) on request DTOs; `@ControllerAdvice` with `@ExceptionHandler`, or `ProblemDetail`, for error mapping.
- `@ConfigurationProperties` records instead of scattered `@Value`; profiles for environments.
- Tests: slice tests (`@WebMvcTest`, `@DataJpaTest`) and Testcontainers when the project uses them, instead of full contexts everywhere.

## Android with Jetpack Compose

**Verified through:** Compose BOM 2025.06.

- Composables are stateless where possible: state hoisted to the caller, events passed up as lambdas; `remember` and `rememberSaveable` for local UI state.
- ViewModels expose `StateFlow` of an immutable UI state, collected with `collectAsStateWithLifecycle`; one-off events as the project models them.
- Unidirectional data flow: UI -> ViewModel -> repository (-> data sources), as in the official architecture guide; Hilt or the project's DI.
- `Modifier` as the first optional parameter of a reusable composable; previews for components.
- Coroutines in `viewModelScope`; no business logic in composables.

## Flutter

**Gates.** Dart 3 features (records, patterns, sealed classes) need SDK 3.0+. Material 3 is the default from Flutter 3.16.

**Verified through:** Flutter 3.38 (Dart 3.10).

- Small widgets composed into larger ones; extract widgets into classes, not helper methods that return widgets.
- `const` constructors everywhere they are possible; `StatelessWidget` unless the widget owns ephemeral state.
- State management with the project's choice (BLoC/Cubit, Riverpod, Provider, MobX, signals); never mix approaches in a feature. Keep business logic out of widgets.
- Immutable state classes with `copyWith` and value equality (the project's `freezed`, `equatable`, or hand-written), or sealed state hierarchies.
- `BuildContext` not used across async gaps without checking `mounted`; dispose controllers, streams, and animation controllers.
- Theme and text styles from `Theme.of(context)` and the design system, not hard-coded values; `ListView.builder` for long lists.
- Follow the project's folder structure (feature-first or layer-first), routing package (go_router, auto_route), and DI (get_it, injectable, Riverpod).

## SwiftUI

**Gates.** `@Observable` (Observation framework) needs iOS 17/macOS 14; before that, `ObservableObject` with `@Published`, `@StateObject`, and `@ObservedObject`. `NavigationStack` needs iOS 16.

**Verified through:** iOS 18.

- Views are lightweight value types; break up large `body`s into subviews.
- State ownership: `@State` for local values (and for `@Observable` models the view owns), `@Binding` for child edits, `@Environment` for shared dependencies; with older targets, `@StateObject` for owned models and `@ObservedObject` for injected ones.
- `.task` for async work tied to a view's lifetime instead of `onAppear` with a detached `Task`.
- Model and service logic outside views; `@MainActor` on UI-facing models.
- Modifiers in a consistent order; custom `ViewModifier`s and styles for reuse.

## React Native

**Verified through:** React Native 0.79.

- The React idioms above, plus the project's navigation library (React Navigation, Expo Router) and its patterns.
- `StyleSheet.create` or the project's styling system (NativeWind, Tamagui, styled-components); no inline style objects created on every render in lists.
- `FlatList`/`FlashList` with `keyExtractor` for lists; avoid heavy work on the JS thread; Reanimated for animations when the project uses it.
- Expo modules and config plugins in Expo projects instead of manual native edits.

## ASP.NET Core

**Verified through:** .NET 9.

- Minimal APIs or controllers, as the project does; endpoint groups or controllers per feature.
- Built-in DI with the right lifetimes (scoped `DbContext`, singleton stateless services); options pattern with validation.
- `async` all the way with `CancellationToken` from the request; EF Core with `AsNoTracking` for reads and projections to DTOs.
- Problem details (`Results.Problem`, `IExceptionHandler` in .NET 8) for errors; `ILogger<T>` with structured templates.

## Ruby on Rails

**Verified through:** Rails 8.0.

- Convention over configuration: RESTful resources and the seven standard actions; names, folders, and tables as Rails expects.
- Skinny controllers; models with validations, scopes, and associations; concerns and service or form objects when the project uses them.
- Active Record idioms: `find_by`, scopes, `includes` to avoid N+1, transactions, callbacks sparingly; strong parameters.
- Background work with Active Job; migrations that are reversible.

## Laravel

**Verified through:** Laravel 12.

- Routes to controllers (or single-action invokable controllers); Form Requests for validation and authorization; API Resources for JSON shaping.
- Eloquent models with relationships, casts, scopes, and eager loading (`with`); query builder for complex queries.
- Service container and facades as the project uses them; jobs, events, and listeners for asynchronous work; policies for authorization.
- Configuration through `config()`, never `env()` outside config files.

## Go HTTP services

**Gates.** Go 1.22 adds method and wildcard patterns to `net/http.ServeMux` (`mux.HandleFunc("GET /invoices/{id}", ...)`, `r.PathValue("id")`).

**Verified through:** Go 1.25.

- Use the project's router (standard library, chi, gin, echo, fiber) and its idioms; with the standard library, `http.Handler` and middleware as `func(http.Handler) http.Handler`.
- Handlers take dependencies through a struct or closure, not globals; pass `r.Context()` down to every I/O call.
- Decode, validate, call the service, encode; errors mapped to status codes in one place.
- `http.Server` with timeouts and graceful shutdown on signals; `log/slog` (1.21+) or the project's logger with structured fields.
- `database/sql`, sqlc, or the project's data layer with contexts, transactions, and `rows.Close()`/`rows.Err()` checks.

## Phoenix

**Verified through:** Phoenix 1.7, LiveView 1.0.

- Contexts as the boundary between the web layer and the domain; controllers and LiveViews call contexts, never `Repo` directly.
- Ecto changesets for validation and casting; `Ecto.Multi` for multi-step transactions; preload associations explicitly.
- LiveView: assigns for state, `handle_event`/`handle_info` for updates, function components for reuse.
