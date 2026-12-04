import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestEnvironment extends Environment {
  const new({
    required this.name,
    required this.type,
    this.color = const Color(0xFF2196F3),
    this.values = const <String, String>{},
  });

  @override
  final String name;

  @override
  final EnvironmentType type;

  @override
  final Color color;

  @override
  final Map<String, String> values;
}

class _FakeEnvironmentApi extends EnvironmentApi {
  new(this.env, this.overrides);

  final Environment env;
  final Map<String, String> overrides;

  @override
  Environment get environment => env;

  @override
  List<Environment> get availableEnvironments => [env];

  @override
  ValueListenable<Environment> get environmentNotifier => ValueNotifier(env);

  @override
  String? getValue(String key, {String? defaultValue}) =>
      overrides[key] ?? env.values[key] ?? defaultValue;

  @override
  Map<String, String> get effectiveValues => {...env.values, ...overrides};

  @override
  Map<String, String> get valueOverrides => overrides;

  @override
  Map<String, bool> get featureOverrides => const {};

  @override
  bool isFeatureEnabled(String key) => env.features[key] ?? false;

  @override
  List<EnvironmentAction> get registeredActions => const [];

  @override
  void registerAction(EnvironmentAction action) {}

  @override
  void registerResetService<T extends Object>() {}

  @override
  void removeValueOverride(String key) => overrides.remove(key);

  @override
  void setFeatureFlag(String key, {required bool value}) {}

  @override
  void setValueOverride(String key, String value) => overrides[key] = value;

  @override
  Future<void> showInspector(
    BuildContext context, {
    String? configValuesLabel,
    String? noValuesLabel,
    GlobalKey<NavigatorState>? navigatorKey,
  }) async {}

  @override
  void updateEnvironment(Environment environment) {}

  @override
  void clearOverrides() => overrides.clear();
}

class _TestStorage extends EnvironmentStorage {
  const new();

  @override
  Future<void> clear() async {}

  @override
  Future<Map<String, bool>> readFeatureOverrides() async => const {};

  @override
  Future<String?> readSelectedEnvironmentName() async => null;

  @override
  Future<Map<String, String>> readValueOverrides() async => const {};

  @override
  Future<void> writeFeatureOverrides(Map<String, bool> overrides) async {}

  @override
  Future<void> writeSelectedEnvironmentName(String name) async {}

  @override
  Future<void> writeValueOverrides(Map<String, String> overrides) async {}
}

void main() {
  group('Environment', () {
    test('equality and hashCode use name and type', () {
      const env1 = _TestEnvironment(name: 'Dev', type: EnvironmentType.dev);
      const env2 = _TestEnvironment(
        name: 'Dev',
        type: EnvironmentType.dev,
        color: Color(0xFFF44336),
      );
      const env3 = _TestEnvironment(name: 'Stg', type: EnvironmentType.stg);

      expect(env1, equals(env2));
      expect(env1.hashCode, equals(env2.hashCode));
      expect(env1, isNot(equals(env3)));
    });

    test('default features and sensitiveKeys are empty', () {
      const env = _TestEnvironment(name: 'Dev', type: EnvironmentType.dev);

      expect(env.features, isEmpty);
      expect(env.sensitiveKeys, isEmpty);
    });

    test('EnvironmentExt helpers identify all environment types', () {
      const dev = _TestEnvironment(name: 'Dev', type: EnvironmentType.dev);
      const qa = _TestEnvironment(name: 'QA', type: EnvironmentType.qa);
      const uat = _TestEnvironment(name: 'UAT', type: EnvironmentType.uat);
      const stg = _TestEnvironment(name: 'Stg', type: EnvironmentType.stg);
      const prod = _TestEnvironment(name: 'Prod', type: EnvironmentType.prod);

      expect(dev.isDevelopment, isTrue);
      expect(qa.isQa, isTrue);
      expect(uat.isUat, isTrue);
      expect(stg.isStaging, isTrue);
      expect(prod.isProduction, isTrue);
      expect(qa.isProduction, isFalse);
      expect(uat.isStaging, isFalse);
    });

    test('EnvironmentValuesExt parses typed values safely', () {
      const env = _TestEnvironment(
        name: 'QA',
        type: EnvironmentType.qa,
        values: {
          'str': 'hello',
          'int': '42',
          'bad_int': 'abc',
          'double': '3.14',
          'bool_true': 'TRUE',
          'bool_false': 'false',
          'bad_bool': 'yes',
          'uri': 'https://qa.example.com/v1',
          'empty': '',
        },
      );

      expect(env.getString('str'), 'hello');
      expect(env.getString('missing', defaultValue: 'fallback'), 'fallback');
      expect(env.requireValue('str'), 'hello');
      expect(() => env.requireValue('missing'), throwsStateError);

      expect(env.getInt('int'), 42);
      expect(env.getInt('bad_int', defaultValue: 10), 10);
      expect(env.getInt('missing'), isNull);

      expect(env.getDouble('double'), 3.14);
      expect(env.getDouble('missing', defaultValue: 1.5), 1.5);

      expect(env.getBool('bool_true'), isTrue);
      expect(env.getBool('bool_false'), isFalse);
      expect(env.getBool('bad_bool', defaultValue: true), isTrue);
      expect(env.getBool('missing'), isNull);

      expect(env.getUri('uri'), Uri.parse('https://qa.example.com/v1'));
      expect(env.getUri('empty'), isNull);
      expect(env.getUri('missing'), isNull);
    });
  });

  group('EnvironmentApiTypedExt & Contracts', () {
    test('EnvironmentApiTypedExt reads values with overrides', () {
      const env = _TestEnvironment(
        name: 'QA',
        type: EnvironmentType.qa,
        values: {
          'str': 'hello',
          'int': '10',
          'bad_int': 'nope',
          'double': '2.5',
          'bool_true': 'true',
          'bool_false': 'FALSE',
          'bad_bool': 'maybe',
          'uri': 'https://api.example.com',
          'empty': '  ',
        },
      );
      final api = _FakeEnvironmentApi(env, {'int': '99'});

      expect(api.requireValue('str'), 'hello');
      expect(() => api.requireValue('missing'), throwsStateError);
      expect(api.getInt('int'), 99);
      expect(api.getInt('bad_int', defaultValue: 5), 5);
      expect(api.getInt('missing'), isNull);
      expect(api.getDouble('double'), 2.5);
      expect(api.getDouble('missing', defaultValue: 1), 1);
      expect(api.getBool('bool_true'), isTrue);
      expect(api.getBool('bool_false'), isFalse);
      expect(api.getBool('bad_bool', defaultValue: true), isTrue);
      expect(api.getBool('missing'), isNull);
      expect(api.getUri('uri'), Uri.parse('https://api.example.com'));
      expect(
        api.getUri('empty', defaultValue: Uri.parse('https://x.y')),
        Uri.parse('https://x.y'),
      );
      expect(api.getUri('missing'), isNull);
    });

    test('EnvironmentAction and EnvironmentStorage can be instantiated', () {
      final action = EnvironmentAction(
        label: 'Ping',
        icon: const IconData(0xe000),
        onTap: (_) {},
      );
      const storage = _TestStorage();

      expect(action.label, 'Ping');
      expect(storage, isA<EnvironmentStorage>());
    });
  });
}
