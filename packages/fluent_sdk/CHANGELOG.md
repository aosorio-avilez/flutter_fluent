## 1.0.0

* **FEAT**: Graduated `fluent_sdk` to stable `1.0.0` targeting Dart `^3.14.0` (`get_it: ^9.3.0`).
* **FEAT**: Added `Fluent.maybeGet<T>({String? instanceName})` and `Fluent.isRegistered<T>({String? instanceName})` for safe dependency lookups.
* **FEAT**: Added hierarchical session scopes via `Fluent.pushScope`, `Fluent.popScope`, and `Fluent.currentScopeName`.
* **FEAT**: Added optional `dispose` callback to `Registry.registerSingleton` and `Registry.registerLazySingleton`.
* **FEAT**: Added declarative module dependency validation via `FluentModule.dependencies` and `MissingModuleDependencyException`.
* **DOCS**: Enabled `public_member_api_docs`, updated `README.md`, `example/`, and achieved 100% dartdoc coverage.

## 0.8.1

* FIX: Track modules in `Fluent.build` only after `onCreate` succeeds so `Fluent.reset` does not invoke `onStop` on uninitialized modules.
* FIX: Ensure `Fluent.reset` invokes `onStop` for all initialized modules and resets the `GetIt` container even if a module throws during `onStop`.
* FIX: Preserve the previous `allowReassignment` setting in `Fluent.mock`.
* FEAT: Add optional `{String? instanceName}` parameter to `Fluent.get` and `Fluent.mock` (100% backwards-compatible).

## 0.8.0

* FEAT: Added `resetLazySingleton` and `unregister` methods to `Registry` interface to support dynamic dependency management.

## 0.7.0

* FIX: Added missing `call` and `get` methods to `Registry` interface.
* REFACTOR: Restored stable registry contract and factory patterns.
* REFACTOR: Improved `Fluent.build` orchestration by using internal registry.
* CHORE: Restored registry orchestrator and updated internal dependency management.
* TEST: Increased unit test coverage for the enhanced Registry API.

## 0.6.0

* Use FutureOr for zero-overhead module initialization
* optimize module initialization
* Upgrade Fluent SDK package to improve performance and prevent race conditions
* Make fluent module async
* Improve Fluent SDK
* Upgrade `get_it` dependency to `v9.2.0`

## 0.5.0

* BREAKING CHANGE: Renamed `build` method to `onCreate` in `FluentModule` to better reflect lifecycle.
* CHORE: Recreated example platforms and updated READMEs.
* FEAT: Added `onStart` and `onStop` lifecycle methods to `FluentModule`.

## 0.4.0

* FIX: Fluent.build now executes modules sequentially to prevent race conditions.
* FIX: Fluent.mock ensures container safety using try/finally.
* REFACTOR: Hidden default constructor.

## 0.3.0

* Upgrade package to flutter version v3.35

## 0.2.2

* Better documentation added
* Dependencies and sdk constraints updated
* Fluent build method improved

## 0.2.1

* Example android and ios platform updated to latest versions
* Example web platform enabled
* Dev dependencies updated

## 0.2.0

* FluentModule `build` method return type was converted to async

## 0.1.2

* `reset` method was added to `Fluent` class to clear all registered objects
* Avoid clear all registered objects before build modules

## 0.1.1+1

* Removed sdk flutter dependency
* Replace `flutter_test` to `test` dependency

## 0.1.1

* Removed flutter dependency

## 0.1.0

* Remove environment dependencies
* Refactor sdk to get objects and mock object through `Fluent` class
* Removed global function `mockApi` and `getApi`
* Added `registerFactory` and `registerLazySingleton` methods to `Registry` interface in order to register a lazy singleton and factory classes
* Refactor `registerSingleton` of `Registry` interface in order to remove the `lazy` parameter
* Removed `fluent_route` from fluent_sdk
* Removed `registerRoute` method from `Registry` interface
* Added `isRegistered` method to `Registry` interface to check if an object is already registered
* Document all the public apis

## 0.0.2

* Update fluent_sdk version on example project and README file.

## 0.0.1

* Initial version.