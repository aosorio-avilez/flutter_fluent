/// Severity levels for log records emitted through `LoggerApi`.
enum FluentLogLevel {
  /// Fine-grained diagnostic information useful during development.
  debug,

  /// Informational messages highlighting application progress.
  info,

  /// Potentially harmful situations or recoverable anomalies.
  warning,

  /// Error events that might still allow the application to continue running.
  error,
}
