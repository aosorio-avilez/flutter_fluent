# flutter_fluent_logger

Modular logging implementation with `Loggy`, release-safe telemetry observers (`LogObserver`), and an optional bounded in-memory log buffer (`InMemoryLogBuffer`) for Flutter and Dart applications.

## Getting Started

### Add dependency

```yaml
dependencies:
  flutter_fluent_logger: ^1.0.0
```

### Build module

In non-product builds (`enableLog: kDebugMode`), logs are pretty-printed to the console. In release builds (`dart.vm.product`), `PrettyPrinter` is tree-shaken away while `observers` continue receiving structured `FluentLogRecord` events filtered by `minLevel`.

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter_fluent_logger/flutter_fluent_logger.dart';

class CrashlyticsObserver extends LogObserver {
  const CrashlyticsObserver();

  @override
  void onLog(FluentLogRecord record) {
    // Forward warning/error events in production
  }
}

final logBuffer = InMemoryLogBuffer(maxEntries: 100);

void main() async {
  await Fluent.build([
    LoggerModule(
      config: LoggerConfig(
        enableLog: kDebugMode,
        globalLogName: 'MyApp',
        minLevel: kReleaseMode ? FluentLogLevel.warning : FluentLogLevel.debug,
        observers: [const CrashlyticsObserver(), logBuffer],
      ),
    ),
  ]);

  runApp(const MainApp());
}
```

### Use it

```dart
final logger = Fluent.get<LoggerApi>();

logger.logDebug('User tapped checkout', metadata: {'cartItems': 3});

try {
  // ...
} on Object catch (error, stackTrace) {
  logger.logError(
    'Checkout failed',
    error: error,
    stackTrace: stackTrace,
    metadata: {'step': 'payment'},
  );
}
```

### QA In-Memory Buffer

Use `InMemoryLogBuffer` to inspect recent logs inside an in-app debug/QA screen:

```dart
final recentLogs = logBuffer.records;
```

## Example

<img src="https://raw.githubusercontent.com/aosorio-avilez/flutter_fluent/main/resources/fluent_logger_example.png" width="400" />
