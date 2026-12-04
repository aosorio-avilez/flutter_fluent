# fluent_logger_api

Abstract logging contracts, structured log records (`FluentLogRecord`), severity levels (`FluentLogLevel`), and observer interfaces (`LogObserver`) for the [`flutter_fluent_logger`](https://pub.dev/packages/flutter_fluent_logger) package.

## Getting Started

```yaml
dependencies:
  fluent_logger_api: ^1.0.0
```

## Usage

Feature packages depend only on `fluent_logger_api` to log messages, errors, stack traces, and structured metadata without pulling concrete console printers into their scope:

```dart
import 'package:fluent_logger_api/fluent_logger_api.dart';

void logFailure(LoggerApi logger, Object error, StackTrace stackTrace) {
  logger.logError(
    'Checkout request failed',
    error: error,
    stackTrace: stackTrace,
    metadata: const {'step': 'payment'},
  );
}
```

Implement `LogObserver` to forward structured `FluentLogRecord` events to Crashlytics, Sentry, or custom analytics sinks:

```dart
class CrashlyticsObserver extends LogObserver {
  const CrashlyticsObserver();

  @override
  void onLog(FluentLogRecord record) {
    if (record.level.index >= FluentLogLevel.warning.index) {
      // Forward record.message, record.error, record.stackTrace, record.metadata
    }
  }
}
```
