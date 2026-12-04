## 2.0.0

- **BREAKING**: Upgraded minimum SDK to Dart `^3.14.0` and Flutter `>=3.50.0`, and updated `fluent_navigation_api` to `^2.0.0`.
- Updated `go_router` constraint to `'>=17.5.0 <19.0.0'`.
- Added location/deep-link navigation methods (`navigateToLocation`, `pushLocation`, `replaceLocation`) to `NavigationApiImpl`.
- Extended `NavigationModule` with `observers`, `redirectWithState`, `errorBuilder`, injectable `navigatorKey`, and `debugLogDiagnostics`.
- Added `registry.registerRoutes(Iterable<RouteBase>)` and debug-time duplicate `GoRoute.name` validation.
- Enabled `public_member_api_docs: true` with 100% dartdoc coverage, regenerated `example/` for Flutter `3.50.1`, and updated `README.md`.

## 1.12.1

- Updated package metadata and repository links.
