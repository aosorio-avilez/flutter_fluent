import 'dart:ui';

import 'package:fluent_environment/fluent_environment.dart';
import 'package:fluent_environment/src/api/environment_api_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockEnvironment extends Mock implements Environment;

void main() {
  test('environment module should register dependencies correctly', () async {
    final mockEnv = MockEnvironment();

    await Fluent.build([EnvironmentModule(environment: mockEnv)]);
    addTearDown(Fluent.reset);

    expect(Fluent.get<Environment>(), isA<Environment>());
    expect(Fluent.get<EnvironmentApi>(), isA<EnvironmentApiImpl>());

    expect(Fluent.get<EnvironmentApi>().environment, equals(mockEnv));
  });

  test('environment module with multiple environments', () async {
    final mockEnv1 = MockEnvironment();
    final mockEnv2 = MockEnvironment();

    await Fluent.build([
      EnvironmentModule(
        environment: mockEnv1,
        availableEnvironments: [mockEnv1, mockEnv2],
      ),
    ]);
    addTearDown(Fluent.reset);

    final api = Fluent.get<EnvironmentApi>();
    expect(api.availableEnvironments, containsAll([mockEnv1, mockEnv2]));
    expect(api.environment, equals(mockEnv1));
    expect(Fluent.get<Environment>(), equals(mockEnv1));

    api.updateEnvironment(mockEnv2);

    expect(api.environment, equals(mockEnv2));
    expect(Fluent.get<Environment>(), equals(mockEnv2));
  });

  test('EnvironmentModule can be instantiated as const', () {
    const env = TestEnvironment();
    const module = EnvironmentModule(environment: env);
    expect(module, isA<EnvironmentModule>());
  });

  test(
    'includes initial environment when missing from availableEnvironments',
    () async {
      final env1 = MockEnvironment();
      final env2 = MockEnvironment();

      await Fluent.build([
        EnvironmentModule(environment: env1, availableEnvironments: [env2]),
      ]);
      addTearDown(Fluent.reset);

      final api = Fluent.get<EnvironmentApi>();
      expect(api.availableEnvironments, equals([env1, env2]));
    },
  );

  test(
    'registerEnvironmentAction is exported from barrel and registers actions',
    () async {
      final env = MockEnvironment();

      await Fluent.build([EnvironmentModule(environment: env)]);
      addTearDown(Fluent.reset);

      final registry = Fluent.get<EnvironmentApi>() as EnvironmentApiImpl;
      registry.registry.registerEnvironmentAction(
        EnvironmentAction(label: 'Barrel Action', onTap: (_) {}),
      );

      expect(
        Fluent.get<EnvironmentApi>().registeredActions.map((a) => a.label),
        contains('Barrel Action'),
      );
    },
  );

  test(
    'restores saved environment and overrides from EnvironmentStorage',
    () async {
      final env1 = MockEnvironment();
      final env2 = MockEnvironment();
      when(() => env1.name).thenReturn('Dev');
      when(() => env2.name).thenReturn('QA');
      when(() => env2.features).thenReturn({'f1': false});
      when(() => env2.values).thenReturn({'url': 'https://qa.example.com'});

      final storage = _InMemoryEnvironmentStorage(
        selectedName: 'QA',
        featureOverrides: {'f1': true},
        valueOverrides: {'url': 'https://override.qa.com'},
      );

      await Fluent.build([
        EnvironmentModule(
          environment: env1,
          availableEnvironments: [env1, env2],
          storage: storage,
        ),
      ]);
      addTearDown(Fluent.reset);

      final api = Fluent.get<EnvironmentApi>();
      expect(api.environment, equals(env2));
      expect(api.isFeatureEnabled('f1'), isTrue);
      expect(api.getValue('url'), 'https://override.qa.com');
    },
  );
}

class _InMemoryEnvironmentStorage extends EnvironmentStorage {
  new({
    this.selectedName,
    this.featureOverrides = const {},
    this.valueOverrides = const {},
  });

  String? selectedName;
  Map<String, bool> featureOverrides;
  Map<String, String> valueOverrides;

  @override
  void clear() {
    selectedName = null;
    featureOverrides = {};
    valueOverrides = {};
  }

  @override
  Map<String, bool> readFeatureOverrides() => featureOverrides;

  @override
  String? readSelectedEnvironmentName() => selectedName;

  @override
  Map<String, String> readValueOverrides() => valueOverrides;

  @override
  void writeFeatureOverrides(Map<String, bool> overrides) {
    featureOverrides = overrides;
  }

  @override
  void writeSelectedEnvironmentName(String name) {
    selectedName = name;
  }

  @override
  void writeValueOverrides(Map<String, String> overrides) {
    valueOverrides = overrides;
  }
}

class TestEnvironment extends Environment {
  const new();

  @override
  String get name => 'Test';

  @override
  Color get color => const Color(0xFF000000);

  @override
  EnvironmentType get type => EnvironmentType.dev;

  @override
  Map<String, String> get values => {};
}
