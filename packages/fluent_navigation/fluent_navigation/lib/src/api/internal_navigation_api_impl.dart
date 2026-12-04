import 'package:fluent_navigation/fluent_navigation.dart';
import 'package:fluent_navigation/src/api/internal_navigation_api.dart';

/// Default [InternalNavigationApi] reading routes from [Registry] or [Fluent].
class InternalNavigationApiImpl extends InternalNavigationApi {
  /// Creates an [InternalNavigationApiImpl].
  const new([this._registry]);

  final Registry? _registry;

  @override
  List<RouteBase> getRegisteredRoutes() {
    final registry = _registry;
    if (registry != null) {
      if (!registry.isRegistered<List<RouteBase>>()) {
        return const <RouteBase>[];
      }
      return registry.get<List<RouteBase>>();
    }
    try {
      return Fluent.get<List<RouteBase>>();
    } on Object {
      return const <RouteBase>[];
    }
  }
}
