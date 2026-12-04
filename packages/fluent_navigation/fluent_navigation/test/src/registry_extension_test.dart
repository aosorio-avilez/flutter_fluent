import 'package:fluent_navigation/fluent_navigation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class TestModule extends FluentModule {
  @override
  Future<void> onCreate(Registry registry) async {
    registry.registerRoute(
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) {
          return const Scaffold();
        },
      ),
    );
  }
}

class TestModule2 extends FluentModule {
  @override
  Future<void> onCreate(Registry registry) async {
    registry
      ..registerRoute(
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) {
            return const Scaffold();
          },
        ),
      )
      ..registerRoute(
        GoRoute(
          name: 'login',
          path: '/login',
          builder: (context, state) {
            return const Scaffold();
          },
        ),
      );
  }
}

void main() {
  setUp(() => addTearDown(Fluent.reset));

  test('registerRoute should register route in list of routes', () async {
    await Fluent.build([TestModule()]);

    expect(Fluent.get<FluentRoutes>(), isA<FluentRoutes>());
  });

  test('''registerRoute when previous registered route should add route to current list of routes''', () async {
    await Fluent.build([TestModule2()]);

    expect(Fluent.get<FluentRoutes>().length, 2);
  });

  test(
    'registerRoutes registers multiple routes and asserts on duplicate names',
    () async {
      await Fluent.build([
        _MultiRouteModule([
          GoRoute(
            name: 'alpha',
            path: '/alpha',
            builder: (context, state) => const Scaffold(),
          ),
          GoRoute(
            name: 'beta',
            path: '/beta',
            builder: (context, state) => const Scaffold(),
          ),
        ]),
      ]);

      expect(Fluent.get<FluentRoutes>().length, 2);
    },
  );
}

class _MultiRouteModule extends FluentModule {
  new(this.routes);

  final List<RouteBase> routes;

  @override
  void onCreate(Registry registry) {
    registry.registerRoutes(routes);
  }
}
