import 'package:fluent_logger_api/src/fluent_log_record.dart';

/// Observer contract for receiving structured [FluentLogRecord] events.
///
/// Implement this interface to forward logs to external telemetry services
/// (such as Crashlytics, Sentry, or Datadog) even in release builds.
abstract class LogObserver {
  /// Creates a [LogObserver].
  const new();

  /// Invoked when a log record passes the configured minimum level filter.
  void onLog(FluentLogRecord record);
}
