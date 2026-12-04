import 'package:fluent_logger_api/fluent_logger_api.dart';

/// Configuration options for `LoggerModule`.
class LoggerConfig {
  /// Creates a configuration for the Logger module.
  ///
  /// [enableLog]: If `true`, logs are printed to the console in non-product
  /// builds (usually controlled by `kDebugMode`).
  /// [globalLogName]: The tag used for the logs (defaults to `'App'`).
  /// [minLevel]: Minimum severity level dispatched to console and [observers].
  /// [observers]: Optional [LogObserver]s that receive [FluentLogRecord]s even
  /// in release builds (`dart.vm.product`).
  const new({
    this.enableLog = false,
    this.globalLogName = 'App',
    this.minLevel = FluentLogLevel.debug,
    this.observers = const <LogObserver>[],
  });

  /// Whether console logging is enabled in non-product builds.
  final bool enableLog;

  /// The tag used for log records (defaults to `'App'`).
  final String globalLogName;

  /// Minimum severity level to record. Defaults to [FluentLogLevel.debug].
  final FluentLogLevel minLevel;

  /// Optional observers notified of log records (active in release too).
  final List<LogObserver> observers;
}
