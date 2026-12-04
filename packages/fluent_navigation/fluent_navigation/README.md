# fluent_navigation

Declarative and imperative navigation for Flutter powered by `GoRouter`,
with deep-link location APIs, custom observers, stateful redirects, and modular
route registration.

## Features (2.0.0)

- **Location & Deep-Link Navigation**: `navigateToLocation`, `pushLocation`, and `replaceLocation` alongside named routes (`navigateTo`, `pushTo`, `replaceWith`).
- **Extensible `NavigationModule`**: Configure `observers`, `redirectWithState`, `errorBuilder`, `navigatorKey`, and `debugLogDiagnostics`.
- **Modular Route Registration**: `registry.registerRoute(route)` and `registry.registerRoutes([...])` with debug-time duplicate route name validation.
- **Reactive Route State**: `currentPath`, `currentLocation`, and `routeListenable`.

## Installation

```yaml
dependencies:
  fluent_navigation: ^2.0.0
```

## Quick Start

```dart
await Fluent.build([
  NavigationModule(
    initialLocation: '/home',
    observers: [MyAnalyticsObserver()],
    redirectWithState: (context, state) {
      return null;
    },
    errorBuilder: (context, state) => NotFoundPage(uri: state.uri),
    debugLogDiagnostics: true,
  ),
  HomeModule(),
]);

final nav = Fluent.get<NavigationApi>();
nav.navigateToLocation('/orders/42?tab=items');
```

## Migration from `1.x` to `2.0.0`

- Requires Dart `^3.14.0` and Flutter `>=3.50.0` (compatible with `go_router` `>=17.5.0 <19.0.0`).
- `fluent_navigation_api` updated to `^2.0.0` (adds `navigateToLocation`, `pushLocation`, `replaceLocation`).
