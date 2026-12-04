import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:go_router/go_router.dart';

/// Type alias for the registered list of [RouteBase] definitions.
typedef FluentRoutes = List<RouteBase>;

/// Extension methods on [Registry] for registering navigation routes.
extension RegistryExtension on Registry {
  /// Registers a single [route] to be mounted by `NavigationModule`.
  ///
  /// In debug mode, asserts that no duplicate [GoRoute.name] is registered.
  void registerRoute(RouteBase route) {
    if (!isRegistered<FluentRoutes>()) {
      registerSingleton<FluentRoutes>((it) => <RouteBase>[]);
    }
    final existing = get<FluentRoutes>();
    assert(() {
      final existingNames = _collectRouteNames(existing);
      final incomingNames = _collectRouteNames(<RouteBase>[route]);
      for (final name in incomingNames) {
        if (existingNames.contains(name)) {
          throw AssertionError(
            'Duplicate GoRoute name "$name" registered in FluentRoutes.',
          );
        }
      }
      return true;
    }(), 'Duplicate GoRoute name check');
    existing.add(route);
  }

  /// Registers multiple [routes] in order.
  void registerRoutes(Iterable<RouteBase> routes) {
    routes.forEach(registerRoute);
  }

  Set<String> _collectRouteNames(Iterable<RouteBase> routes) {
    final names = <String>{};
    for (final route in routes) {
      if (route is GoRoute && route.name != null) {
        names.add(route.name!);
      }
      if (route.routes.isNotEmpty) {
        names.addAll(_collectRouteNames(route.routes));
      }
    }
    return names;
  }
}
