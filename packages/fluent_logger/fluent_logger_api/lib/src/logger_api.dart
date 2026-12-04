/// Interface defining the public contract for Fluent logging operations.
abstract class LoggerApi {
  /// Creates a [LoggerApi].
  const new();

  /// Logs a debug-level [message] with optional structured [metadata].
  void logDebug(dynamic message, {Map<String, Object?>? metadata});

  /// Logs an info-level [message] with optional structured [metadata].
  void logInfo(dynamic message, {Map<String, Object?>? metadata});

  /// Logs a warning-level [message] with optional [error], [stackTrace],
  /// and structured [metadata].
  void logWarning(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  });

  /// Logs an error-level [message] with optional [error], [stackTrace],
  /// and structured [metadata].
  void logError(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  });
}
