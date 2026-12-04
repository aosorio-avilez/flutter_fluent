import 'package:fluent_logger_api/fluent_logger_api.dart';

/// Sample [LogObserver] forwarding structured errors to an external sink.
class ConsoleObserver extends LogObserver {
  const new();

  @override
  void onLog(FluentLogRecord record) {
    if (record.level == FluentLogLevel.error) {
      // Forward to Crashlytics, Sentry, etc.
    }
  }
}

/// Minimal [LoggerApi] implementation illustrating the contract.
class SimpleLogger extends LoggerApi {
  const new(this.observer);

  final LogObserver observer;

  @override
  void logDebug(dynamic message, {Map<String, Object?>? metadata}) {
    observer.onLog(
      FluentLogRecord(
        level: FluentLogLevel.debug,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  @override
  void logInfo(dynamic message, {Map<String, Object?>? metadata}) {
    observer.onLog(
      FluentLogRecord(
        level: FluentLogLevel.info,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  @override
  void logWarning(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    observer.onLog(
      FluentLogRecord(
        level: FluentLogLevel.warning,
        message: message,
        timestamp: DateTime.now(),
        error: error,
        stackTrace: stackTrace,
        metadata: metadata,
      ),
    );
  }

  @override
  void logError(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    observer.onLog(
      FluentLogRecord(
        level: FluentLogLevel.error,
        message: message,
        timestamp: DateTime.now(),
        error: error,
        stackTrace: stackTrace,
        metadata: metadata,
      ),
    );
  }
}

void main() {
  const logger = SimpleLogger(ConsoleObserver());
  logger
    ..logInfo('App started', metadata: const {'env': 'prod'})
    ..logError('Payment failed', error: StateError('timeout'));
}
