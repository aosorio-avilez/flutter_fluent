import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:flutter/widgets.dart';

/// Sample [Environment] demonstrating typed configuration readers and flags.
class QaEnvironment extends Environment {
  const new();

  @override
  Color get color => const Color(0xFF6A1B9A);

  @override
  String get name => 'QA';

  @override
  EnvironmentType get type => EnvironmentType.qa;

  @override
  Map<String, String> get values => const {
    'base_url': 'https://qa.api.example.com',
    'timeout_seconds': '30',
    'retry_multiplier': '1.5',
    'enable_analytics': 'false',
  };

  @override
  Map<String, bool> get features => const {'new_checkout': true};
}

void main() {
  const env = QaEnvironment();

  final baseUrl = env.getUri('base_url');
  final timeout = env.getInt('timeout_seconds', defaultValue: 15);
  final multiplier = env.getDouble('retry_multiplier', defaultValue: 1);
  final analytics = env.getBool('enable_analytics', defaultValue: true);

  debugPrint(
    'Env=${env.name} (qa=${env.isQa}) baseUrl=$baseUrl '
    'timeout=$timeout multiplier=$multiplier analytics=$analytics',
  );
}
