import 'package:fluent_logger_api/src/fluent_log_level.dart';

/// Immutable structured log entry delivered to `LogObserver` instances.
class FluentLogRecord {
  /// Creates a [FluentLogRecord].
  const new({
    required this.level,
    required this.message,
    required this.timestamp,
    this.loggerName,
    this.error,
    this.stackTrace,
    this.metadata,
  });

  /// Severity level of the log entry.
  final FluentLogLevel level;

  /// Log message payload.
  final dynamic message;

  /// Timestamp when the log entry was created.
  final DateTime timestamp;

  /// Optional logger tag or name associated with this record.
  final String? loggerName;

  /// Optional error object associated with the log entry.
  final Object? error;

  /// Optional stack trace associated with the log entry.
  final StackTrace? stackTrace;

  /// Optional structured key-value metadata attached to the log entry.
  final Map<String, Object?>? metadata;
}
