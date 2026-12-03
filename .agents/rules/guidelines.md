# Fluent Toolkit Blueprint & Developer Guide

This document serves as the primary guide for AI agents and developers working on the `flutter_fluent` codebase. It outlines the technology stack, architectural patterns, coding standards, `pub.dev` quality gates, and project structure for this toolkit monorepo.

## 1. Tech Stack

- **Language:** Dart (`^3.14.0`)
- **Framework:** Flutter (`>=3.50.0`, pinned to `3.50.1` via `.fvmrc` and `.fvm/fvm_config.json`)
- **Version Management:** FVM (Flutter Version Management)
- **Monorepo Management:** [Melos](https://pub.dev/packages/melos) (`^8.5.0`)
- **UI Design Systems:** `material_ui` (`^1.12.0`) and `cupertino_ui` (`^1.1.7`) — decoupled from `package:flutter/material.dart` and `package:flutter/cupertino.dart`
- **Dependency Injection:** `fluent_sdk` (Service Locator and module lifecycle via `Fluent.get<T>()`)
- **Navigation:** `fluent_navigation` (wrapper around `go_router`)
- **Localization:** `fluent_localization`
- **Networking:** `fluent_networking` (wrapper around `dio`, `equatable`, and interceptors)
- **Logging:** `fluent_logger` (published on pub.dev as `flutter_fluent_logger` for historical reasons; `fluent_logger_api` for contracts)
- **Environment Management:** `fluent_environment`
- **Server-Driven UI / Headless CMS:** `fluent_cms`
- **Linting:** `very_good_analysis` (`^11.0.0`)
- **Testing:** Native `flutter test` / `dart test` with `mocktail` (`>=1.0.3`), randomized ordering, and `>= 90%` coverage requirement (`cover`)

## 2. Project Structure

This project is a **Toolkit Monorepo** managed by Dart Pub Workspaces and Melos, providing a cohesive set of packages for building scalable Flutter applications.

### Top-Level Directories

- **`packages/`**: Contains all the toolkit modules.
  - Most major components are split into two strictly separated packages:
    - **`fluent_<name>`**: The implementation package. Contains core logic, internal details, `example/`, and `test/`.
    - **`fluent_<name>_api`**: The public API package. Defines abstract interfaces, models, contracts, its own `example/main.dart`, and `test/` suite.
  - **`packages/fluent_sdk`**: The core infrastructure package providing the module system, registry, and Dependency Injection (does not have a separate `_api` package).

### Internal Package Structure

Inside an implementation package (`packages/fluent_<name>/fluent_<name>/`):

- **`lib/fluent_<name>.dart`**: The **Barrel File**. The ONLY file that exports public elements of the implementation.
- **`lib/src/`**: Internal implementation (never imported directly by external consumers).
  - **`api/`**: Concrete implementations of the interfaces defined in the `_api` package.
  - **`interceptors/` / `widgets/` / `utils/`**: Domain-specific helpers.
  - **`<namespace>_module.dart`**: The module definition extending `FluentModule`. Registers dependencies and handles cleanup in `onStop()`.
- **`example/`**: A standalone Flutter application demonstrating how to integrate and use the package.
- **`test/`**: Unit and widget tests (`test/mocks/` and `test/src/` mirroring `lib/src/`).

Inside a contract package (`packages/fluent_<name>/fluent_<name>_api/`):

- **`lib/fluent_<name>_api.dart`**: Barrel file exporting pure interfaces, DTOs, and extensions.
- **`example/main.dart`**: Minimal, runnable example required by `pub.dev` (`pana`) demonstrating the contract.
- **`test/`**: Unit tests covering DTO equality, defaults, and helpers (`>= 90%` coverage).

## 3. Architecture & Patterns

### Dependency Injection & Module System

- Use `fluent_sdk` for DI and package initialization.
- Register dependencies in `onCreate` using `registerLazySingleton` wherever possible to minimize app startup cost:
```dart
@override
FutureOr<void> onCreate(Registry registry) {
  registry.registerLazySingleton<MyApi>((it) => MyApiImpl());
}
```
- **Constructor Injection:** Always inject dependencies through the class constructor for internal logic to facilitate isolated unit testing.
- **Cleanup:** Release `ChangeNotifier`s, streams, routers, and listeners inside `FluentModule.onStop()`.

### Module Orchestration

`Fluent.build()` initializes modules sequentially in dependency order inside the consumer app's `main.dart` or `bootstrap.dart`:
```dart
await Fluent.build([
  EnvironmentModule(),
  NetworkingModule(config: NetworkingConfig()),
  NavigationModule(),
]);
```

### API Separation & Decoupled UI Rules (Flutter >= 3.48 / 3.50)

- **No `flutter/material.dart` or `flutter/cupertino.dart`:** Both libraries are deprecated after Flutter `3.47.0-0.0.pre`. Never import them in `lib/`, `test/`, or `example/`.
- **Contract Packages (`*_api`):** Import only `package:flutter/widgets.dart` or `package:flutter/foundation.dart` (unless the contract explicitly models design-system tokens like `ThemeData`/`ColorScheme`, in which case use `package:material_ui/material_ui.dart`).
- **Implementation & Example Packages:** Import `package:material_ui/material_ui.dart` and/or `package:cupertino_ui/cupertino_ui.dart` for Material and Cupertino widgets and localizations (`GlobalMaterialLocalizations`, `GlobalCupertinoLocalizations`).
- **Strict Boundaries:** Never import code from `fluent_<name>/lib/src/` into another package. Always depend on `fluent_<name>_api`.

## 4. Naming Conventions

- **Files & Directories:** `snake_case` (e.g., `navigation_module.dart`, `internal_navigation_api.dart`).
- **Classes:** `PascalCase` (e.g., `FluentModule`, `NavigationApi`).
- **Variables & Functions:** `camelCase` (e.g., `isRegistered`, `getRegisteredRoutes`).
- **Tests:** Must end with `_test.dart`. Mocks should be named `[concept]_mock.dart`.

## 5. Development Commands

Run these commands from the root of the repository using `melos` and `fvm`:

- **Clean Workspace:** `melos clean`
- **Bootstrap Dependencies:** `melos bs` (or `fvm flutter pub get --offline` in offline environments)
- **Format Code:** `melos run format`
- **Analyze Code:** `melos run analyze`
- **Analyze Examples:** `melos exec --scope="*example*" -- "flutter analyze --no-pub"`
- **Run Tests:** `melos test`
- **Run Coverage:** `melos coverage`

*Note: When running an `example/` app manually, use `fvm flutter run` within the respective example directory.*

## 6. Production Performance, Safety & Maintainer Rules

1. **Library Mindset:** Prioritize backwards compatibility, strict API contracts, and semantic versioning (`SemVer`).
2. **Respect Module Boundaries:** An `_api` package must NEVER depend on its implementation counterpart.
3. **Barrel File Strictness:** Internal classes stay under `lib/src/` and are not exported unless explicitly part of the public API.
4. **Tree-Shaking & Release Safety:** Guard debug-only tooling (e.g., `PrettyPrinter`, verbose HTTP/cURL loggers) with `!const bool.fromEnvironment('dart.vm.product')` and prefer `NoOp` implementations with `@pragma('vm:prefer-inline')` for zero overhead in release builds. Never expose QA inspectors in `kReleaseMode` on production environments unless explicitly opted in.
5. **Flutter Web Compatibility:** Always guard `Isolate.run(...)` with `!kIsWeb` (or `!const bool.fromEnvironment('dart.library.js_interop')`) so large payloads and localization files fall back to synchronous parsing on Web.
6. **Hot-Path Efficiency:** Avoid closure allocations (`Iterable.any`/`forEach`) in hot paths (`isSupported`, log line loops); use `for-in` loops and `RegExp.replaceAllMapped` for single-pass string interpolation.
7. **Living Documentation Mandate:** Whenever you modify or add public behavior in a package, you MUST update:
   - `README.md` (in both `_api` and implementation packages)
   - `example/` (`example/main.dart` for `_api` and the demo app for implementation)
   - `CHANGELOG.md` and `dartdoc` comments (`///`)

## 7. `pub.dev` 160/160 Score Checklist

Before preparing any release, verify each affected package satisfies all `pana` scoring criteria:

- [ ] **Pubspec Metadata:** `description` is between **60 and 180 characters**, `repository`, `issue_tracker`, and `topics` are present.
- [ ] **Documentation (`20/20`):** `public_member_api_docs: true` passes with 100% dartdoc coverage (including library directive, constructors, and extensions) and `example/` exists (`example/main.dart` for `_api` packages).
- [ ] **Static Analysis (`50/50`):** `flutter analyze --no-pub` and `dart format . --set-exit-if-changed` report 0 errors, warnings, lints, or deprecations.
- [ ] **Up-to-Date Dependencies (`40/40`):** `fvm dart pub outdated --no-dev-dependencies --up-to-date --no-dependency-overrides` confirms all direct and transitive constraints allow the latest stable versions.
- [ ] **Cross-Platform & Tests:** Compatible across Android, iOS, Web, Windows, Linux, and macOS, with `>= 90%` test coverage.

## 8. Git & PR Conventions

### Commit Messages

We follow [Conventional Commits](https://www.conventionalcommits.org/):
- **`feat`**: New toolkit feature/module.
- **`fix`**: Bug fix in a package.
- **`test`**: Adding or fixing unit tests.
- **`refactor`**: Internal package cleanup without API changes.
- **`docs`**: Documentation changes (`README.md`, dartdoc).
- **`chore`**: Workspace updates, Melos config, CI/CD changes.

**Example:** `feat(networking): add support for global header interceptors`

### Pull Requests

- Use the provided template at `.github/PULL_REQUEST_TEMPLATE.md`.
- **Write for a non-technical audience:** Briefly describe the changes made and their impact on consumer applications.
- Generate an accurate Conventional Commit PR title.
- Present the PR description in raw markdown (` ```markdown ` code block) in English, ready to copy and paste.
- Ensure all packages pass `melos run format`, `melos run analyze`, `melos test`, and `melos coverage`.
- Update `CHANGELOG.md`, `README.md`, and `example/` in all affected packages.

## 9. Release & Topological Publishing

When preparing a release:

1. **Analyze Commits & Update Docs:** Update `CHANGELOG.md`, `README.md`, and `example/` for affected packages.
2. **Update Versions:** Bump `pubspec.yaml` versions following SemVer (`MAJOR.MINOR.PATCH`), keeping `_api` and implementation constraints synchronized.
3. **Sync & Validate Workspace:** Run `melos clean && melos bs`, `melos run format`, `melos run analyze`, `melos test`, and `melos coverage`.
4. **Dry-Run Check:** Run `fvm dart pub publish --dry-run` in each target package directory.
5. **Automated CI/CD Release:** Merging to `main` triggers `.github/workflows/release.yml`, which creates `<package>-v<version>` tags in topological order (Tier 1: `fluent_sdk` -> Tier 2: `*_api` -> Tier 3: implementations) and triggers `.github/workflows/publish.yml` via OIDC.
