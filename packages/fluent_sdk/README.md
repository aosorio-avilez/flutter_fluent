# fluent_sdk

Modular dependency injection, lifecycle orchestration, and scoped service locator for Flutter and Dart applications.

## Getting Started

### Add dependency

```yaml
dependencies:
  fluent_sdk: ^1.0.0
```

### Define a feature API, implementation, and module

```dart
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:material_ui/material_ui.dart';

abstract class HomeApi {
  Widget getHomePage();
}

class HomeApiImpl implements HomeApi {
  @override
  Widget getHomePage() {
    return Scaffold(
      appBar: AppBar(title: const Text('Fluent SDK Demo')),
      body: const Center(child: Text('Hello from Fluent SDK')),
    );
  }
}

class HomeModule extends FluentModule {
  @override
  Future<void> onCreate(Registry registry) async {
    registry.registerLazySingleton<HomeApi>(
      (it) => HomeApiImpl(),
      dispose: (api) {
        // Optional cleanup callback invoked on unregister or reset.
      },
    );
  }
}
```

### Build modules and declare dependencies

Modules can declare `dependencies` to enforce initialization order at startup:

```dart
class AnalyticsModule extends FluentModule {
  @override
  List<Type> get dependencies => const [HomeModule];

  @override
  void onCreate(Registry registry) {
    // Safely depends on HomeModule already being initialized.
  }
}

void main() async {
  await Fluent.build([
    HomeModule(),
    AnalyticsModule(),
  ]);

  runApp(const MainApp());
}
```

### Resolve dependencies safely

```dart
// Throws StateError if not registered
final homeApi = Fluent.get<HomeApi>();

// Safe lookup returning null when optional/unregistered
final optionalApi = Fluent.maybeGet<HomeApi>();

// Check registration status
if (Fluent.isRegistered<HomeApi>()) {
  // ...
}
```

### Scoped Sessions (Login / Logout)

Push hierarchical scopes for authenticated user sessions and pop them cleanly on logout without resetting root modules:

```dart
// On user login:
await Fluent.pushScope(
  'user_session',
  modules: [UserSessionModule()],
);

// On user logout (runs onStop in reverse order and disposes scope):
await Fluent.popScope();
```

### Dynamic Registry Management

```dart
// Reset a lazy singleton (it will be recreated on next access)
registry.resetLazySingleton<HomeApi>();

// Unregister a service completely
registry.unregister<HomeApi>();
```

## Example

<img src="https://raw.githubusercontent.com/aosorio-avilez/flutter_fluent/main/resources/fluent_sdk_example.png" width="400" />
