## 2.0.0

- **BREAKING**: Upgraded minimum SDK to Dart `^3.14.0` and Flutter `>=3.50.0`.
- **BREAKING**: Extended `NavigationApi` with location/deep-link navigation methods:
  - `navigateToLocation(String location, {Object? extra})`
  - `pushLocation<T>(String location, {Object? extra})`
  - `replaceLocation(String location, {Object? extra})`
- Added `const NavigationApi()` constructor, `example/main.dart`, unit tests, and 100% `public_member_api_docs` coverage.

## 1.4.0

- Added `currentPath`, `currentLocation`, and `routeListenable` to `NavigationApi`.
