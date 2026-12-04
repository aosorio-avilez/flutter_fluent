import 'dart:async';

import 'package:fluent_environment/src/api/environment_api_impl.dart';
import 'package:fluent_environment/src/registry_extension.dart';
import 'package:fluent_environment/src/widgets/environment_inspector.dart';
import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/registry_mock.dart';

class MockEnvironment extends Mock implements Environment;

void main() {
  test('verify environment getter returns the injected instance', () {
    final mockEnv = MockEnvironment();
    final mockRegistry = MockRegistry();
    final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry);

    expect(api.environment, equals(mockEnv));
  });

  test('updateEnvironment should update the current environment', () {
    final mockEnv1 = MockEnvironment();
    final mockEnv2 = MockEnvironment();
    final mockRegistry = MockRegistry();
    final api = EnvironmentApiImpl(mockEnv1, [
      mockEnv1,
      mockEnv2,
    ], mockRegistry);

    expect(api.environment, equals(mockEnv1));

    api.updateEnvironment(mockEnv2);

    expect(api.environment, equals(mockEnv2));
  });

  test('environmentNotifier should emit new environment on update', () {
    final mockEnv1 = MockEnvironment();
    final mockEnv2 = MockEnvironment();
    final mockRegistry = MockRegistry();
    final api = EnvironmentApiImpl(mockEnv1, [
      mockEnv1,
      mockEnv2,
    ], mockRegistry);
    var notified = false;

    api.environmentNotifier.addListener(() {
      notified = true;
    });

    api.updateEnvironment(mockEnv2);

    expect(notified, isTrue);
    expect(api.environmentNotifier.value, equals(mockEnv2));
  });

  test(
    'registerResetService should call registry.resetLazySingleton on update',
    () {
      final mockEnv1 = MockEnvironment();
      final mockEnv2 = MockEnvironment();
      final mockRegistry = MockRegistry();
      EnvironmentApiImpl(mockEnv1, [mockEnv1, mockEnv2], mockRegistry)
        ..registerResetService<String>()
        ..updateEnvironment(mockEnv2);

      verify(() => mockRegistry.resetLazySingleton<String>()).called(1);
    },
  );

  testWidgets(
    'showInspector should display EnvironmentInspector in bottom sheet',
    (tester) async {
      final mockEnv = MockEnvironment();
      when(() => mockEnv.name).thenReturn('Test');
      when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
      when(() => mockEnv.color).thenReturn(Colors.red);
      when(() => mockEnv.values).thenReturn({});
      when(() => mockEnv.features).thenReturn({});
      when(() => mockEnv.sensitiveKeys).thenReturn({});

      final mockRegistry = MockRegistry();
      when(() => mockRegistry.isRegistered<FluentEnvironmentActions>())
          .thenReturn(false);
      final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => api.showInspector(context),
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(EnvironmentInspector), findsOneWidget);
      expect(find.text('Test'), findsOneWidget);
    },
  );

  testWidgets('showInspector should use navigatorKey if provided', (
    tester,
  ) async {
    final mockEnv = MockEnvironment();
    when(() => mockEnv.name).thenReturn('Test');
    when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
    when(() => mockEnv.color).thenReturn(Colors.red);
    when(() => mockEnv.values).thenReturn({});
    when(() => mockEnv.features).thenReturn({});
    when(() => mockEnv.sensitiveKeys).thenReturn({});

    final navigatorKey = GlobalKey<NavigatorState>();
    final mockRegistry = MockRegistry();
    when(() => mockRegistry.isRegistered<FluentEnvironmentActions>())
        .thenReturn(false);
    final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        navigatorKey: navigatorKey,
        home: const Scaffold(body: Text('Home')),
      ),
    );

    // The inspector is shown asynchronously, but we don't need to await it
    // here as we pump the tester afterwards.
    unawaited(
      api.showInspector(
        navigatorKey.currentContext!,
        navigatorKey: navigatorKey,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(EnvironmentInspector), findsOneWidget);
  });

  group('Feature Flags', () {
    test('isFeatureEnabled returns value from environment if no override', () {
      final mockEnv = MockEnvironment();
      when(() => mockEnv.features)
          .thenReturn({'feature1': true, 'feature2': false});
      final mockRegistry = MockRegistry();
      final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry);

      expect(api.isFeatureEnabled('feature1'), isTrue);
      expect(api.isFeatureEnabled('feature2'), isFalse);
      expect(api.isFeatureEnabled('unknown'), isFalse);
    });

    test('isFeatureEnabled returns value from override if present', () {
      final mockEnv = MockEnvironment();
      when(() => mockEnv.features).thenReturn({'feature1': true});
      final mockRegistry = MockRegistry();
      final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry)
        ..setFeatureFlag('feature1', value: false)
        ..setFeatureFlag('feature2', value: true);

      expect(api.isFeatureEnabled('feature1'), isFalse);
      expect(api.isFeatureEnabled('feature2'), isTrue);
    });

    test('setFeatureFlag notifies listeners', () {
      final mockEnv = MockEnvironment();
      when(() => mockEnv.features).thenReturn({});
      final mockRegistry = MockRegistry();
      final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry);
      var notified = false;

      api.environmentNotifier.addListener(() {
        notified = true;
      });

      api.setFeatureFlag('feature1', value: true);

      expect(notified, isTrue);
    });

    test('updateEnvironment clears feature overrides', () {
      final mockEnv1 = MockEnvironment();
      final mockEnv2 = MockEnvironment();
      when(() => mockEnv1.features).thenReturn({'feature1': true});
      when(() => mockEnv2.features).thenReturn({'feature1': true});
      final mockRegistry = MockRegistry();
      final api = EnvironmentApiImpl(mockEnv1, [
        mockEnv1,
        mockEnv2,
      ], mockRegistry)..setFeatureFlag('feature1', value: false);

      expect(api.isFeatureEnabled('feature1'), isFalse);

      api.updateEnvironment(mockEnv2);

      expect(api.isFeatureEnabled('feature1'), isTrue);
    });
  });

  group('Actions', () {
    test('registerAction adds to internal actions and notifies', () {
      final mockEnv = MockEnvironment();
      final mockRegistry = MockRegistry();
      when(() => mockRegistry.isRegistered<FluentEnvironmentActions>())
          .thenReturn(false);
      final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry);
      var notified = false;
      api.environmentNotifier.addListener(() => notified = true);

      final action = EnvironmentAction(label: 'Action', onTap: (_) {});
      api.registerAction(action);

      expect(api.registeredActions, contains(action));
      expect(notified, isTrue);
    });

    test('registeredActions combines internal and registry actions', () {
      final mockEnv = MockEnvironment();
      final mockRegistry = MockRegistry();
      final registryAction = EnvironmentAction(
        label: 'Registry',
        onTap: (_) {},
      );
      when(() => mockRegistry.isRegistered<FluentEnvironmentActions>())
          .thenReturn(true);
      when(() => mockRegistry.get<FluentEnvironmentActions>())
          .thenReturn([registryAction]);

      final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry);
      final internalAction = EnvironmentAction(
        label: 'Internal',
        onTap: (_) {},
      );

      api.registerAction(internalAction);

      expect(api.registeredActions, contains(registryAction));
      expect(api.registeredActions, contains(internalAction));
      expect(api.registeredActions.length, equals(2));
    });
  });

  group('Value Overrides & Typed Readers', () {
    test('setValueOverride, removeValueOverride, and clearOverrides work', () {
      final mockEnv = MockEnvironment();
      when(() => mockEnv.values)
          .thenReturn({'base_url': 'https://dev.example.com', 'timeout': '15'});
      when(() => mockEnv.features).thenReturn({'f1': false});
      final mockRegistry = MockRegistry();

      final api = EnvironmentApiImpl(mockEnv, [mockEnv], mockRegistry)
        ..registerResetService<String>()
        ..setValueOverride('base_url', 'https://override.example.com')
        ..setFeatureFlag('f1', value: true);

      expect(api.getValue('base_url'), 'https://override.example.com');
      expect(api.getUri('base_url'), Uri.parse('https://override.example.com'));
      expect(api.getInt('timeout'), 15);
      expect(api.requireValue('timeout'), '15');
      expect(api.valueOverrides, {'base_url': 'https://override.example.com'});
      expect(api.effectiveValues, {
        'base_url': 'https://override.example.com',
        'timeout': '15',
      });
      verify(() => mockRegistry.resetLazySingleton<String>()).called(1);

      api.removeValueOverride('base_url');
      expect(api.getValue('base_url'), 'https://dev.example.com');
      verify(() => mockRegistry.resetLazySingleton<String>()).called(1);

      api
        ..setValueOverride('timeout', '30')
        ..clearOverrides();

      expect(api.valueOverrides, isEmpty);
      expect(api.featureOverrides, isEmpty);
      expect(api.getInt('timeout'), 15);
    });
  });
}
