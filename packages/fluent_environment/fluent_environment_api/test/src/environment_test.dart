import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestEnvironment extends Environment {
  const new({
    required this.name,
    required this.type,
    this.color = const Color(0xFF2196F3),
  });

  @override
  final String name;

  @override
  final EnvironmentType type;

  @override
  final Color color;

  @override
  Map<String, String> get values => const {};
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

    test('EnvironmentExt helpers identify environment types', () {
      const dev = _TestEnvironment(name: 'Dev', type: EnvironmentType.dev);
      const stg = _TestEnvironment(name: 'Stg', type: EnvironmentType.stg);
      const prod = _TestEnvironment(name: 'Prod', type: EnvironmentType.prod);

      expect(dev.isDevelopment, isTrue);
      expect(dev.isStaging, isFalse);
      expect(dev.isProduction, isFalse);

      expect(stg.isDevelopment, isFalse);
      expect(stg.isStaging, isTrue);
      expect(stg.isProduction, isFalse);

      expect(prod.isDevelopment, isFalse);
      expect(prod.isStaging, isFalse);
      expect(prod.isProduction, isTrue);
    });
  });
}
