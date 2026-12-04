# fluent_environment

Modular environment switching, feature flags, runtime configuration overrides, typed value readers, optional QA persistence, and an interactive inspector for Flutter.

## Getting Started

### Add dependency

```yaml
dependencies:
  fluent_environment: ^1.0.0
```

### Define environments

```dart
import 'package:fluent_environment/fluent_environment.dart';
import 'package:material_ui/material_ui.dart';

class QaEnvironment extends Environment {
  const QaEnvironment();

  @override
  String get name => 'QA';

  @override
  Color get color => Colors.purple;

  @override
  EnvironmentType get type => EnvironmentType.qa;

  @override
  Map<String, String> get values => const {
    'base_url': 'https://qa.api.example.com',
    'timeout_seconds': '30',
  };

  @override
  Map<String, bool> get features => const {'new_payment_flow': true};
}
```

### Build module (with optional QA persistence)

```dart
void main() async {
  await Fluent.build([
    EnvironmentModule(
      environment: const QaEnvironment(),
      availableEnvironments: const [QaEnvironment(), ProdEnvironment()],
      // Optional: persist selected environment and overrides across restarts
      // storage: MySharedPrefsEnvironmentStorage(),
    ),
  ]);

  runApp(const MainApp());
}
```

### Read typed configuration & override at runtime

```dart
final api = Fluent.get<EnvironmentApi>();

// Type-safe reads that respect runtime overrides
final baseUrl = api.getUri('base_url');
final timeout = api.getInt('timeout_seconds', defaultValue: 15);
final isPaymentEnabled = api.isFeatureEnabled('new_payment_flow');

// Override configuration values or feature flags at runtime
api
  ..setValueOverride('base_url', 'https://local-tunnel.ngrok.io')
  ..setFeatureFlag('new_payment_flow', value: false);

// Restore defaults
api.clearOverrides();
```

### Wrap your app with `EnvironmentBanner`

```dart
MaterialApp(
  navigatorKey: navigatorKey,
  builder: (context, child) => EnvironmentBanner(
    enableInspector: true,
    allowInspectorInRelease: false, // Safety guard in production release builds
    navigatorKey: navigatorKey,
    child: child!,
  ),
  home: const HomePage(),
);
```

Long-pressing the banner opens the **Environment Inspector**, where QA can switch environments, search values/flags, toggle features, edit values live, and trigger custom `EnvironmentAction`s.

## Example

<img src="https://raw.githubusercontent.com/aosorio-avilez/flutter_fluent/main/resources/fluent_environment_example.png" width="400" />
