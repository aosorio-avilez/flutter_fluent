# fluent_navigation_api

Core navigation contracts and location-based routing APIs for the Fluent SDK
ecosystem.

Decouples application features and modular packages from concrete router
implementations such as `GoRouter`.

## Features (2.0.0)

- **Named Route Navigation**: `navigateTo`, `pushTo`, `replaceWith`, `pop`, and `popUntil`.
- **Deep-Link / Location Navigation**: `navigateToLocation`, `pushLocation`, and `replaceLocation` for direct URI navigation.
- **Reactive State**: `currentPath`, `currentLocation`, and `routeListenable`.

## Installation

```yaml
dependencies:
  fluent_navigation_api: ^2.0.0
```

## Migration from `1.x` to `2.0.0`

- Custom implementations of `NavigationApi` must now implement:
  - `navigateToLocation(String location, {Object? extra})`
  - `pushLocation<T>(String location, {Object? extra})`
  - `replaceLocation(String location, {Object? extra})`
- Requires Dart `^3.14.0` and Flutter `>=3.50.0`.
