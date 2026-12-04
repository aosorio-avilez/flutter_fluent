# fluent_environment_api

Abstract environment configuration, feature flag, typed reader, storage, and inspector contracts for [`fluent_environment`](https://pub.dev/packages/fluent_environment).

## Getting Started

```yaml
dependencies:
  fluent_environment_api: ^1.0.0
```

## Usage

Define environments using `EnvironmentType` (`dev`, `qa`, `uat`, `stg`, `prod`) and read typed values safely via `EnvironmentValuesExt` or `EnvironmentApiTypedExt`:

```dart
import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:flutter/widgets.dart';

class QaEnvironment extends Environment {
  const QaEnvironment();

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
    'enable_analytics': 'false',
  };
}

void readConfig(EnvironmentApi api) {
  final baseUrl = api.getUri('base_url');
  final timeout = api.getInt('timeout_seconds', defaultValue: 15);
  final analytics = api.getBool('enable_analytics', defaultValue: true);
}
```
