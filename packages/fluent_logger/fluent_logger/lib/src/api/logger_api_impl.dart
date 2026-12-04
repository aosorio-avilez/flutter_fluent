import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:loggy/loggy.dart';

/// Concrete [LoggerApi] implementation delegating to [Loggy] and/or
/// structured [LogObserver]s.
class LoggerApiImpl extends LoggerApi {
  /// Creates a [LoggerApiImpl].
  ///
  /// When `loggy` is `null` (such as in release builds with telemetry
  /// [_observers]), console output is skipped while observers still receive
  /// structured [FluentLogRecord] events.
  const new(
    this._loggy, {
    this._observers = const <LogObserver>[],
    this._minLevel = FluentLogLevel.debug,
    this._loggerName,
  });

  final Loggy? _loggy;
  final List<LogObserver> _observers;
  final FluentLogLevel _minLevel;
  final String? _loggerName;

  @override
  @pragma('vm:prefer-inline')
  void logDebug(dynamic message, {Map<String, Object?>? metadata}) {
    _dispatch(
      level: FluentLogLevel.debug,
      loggyLevel: LogLevel.debug,
      message: message,
      metadata: metadata,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  void logInfo(dynamic message, {Map<String, Object?>? metadata}) {
    _dispatch(
      level: FluentLogLevel.info,
      loggyLevel: LogLevel.info,
      message: message,
      metadata: metadata,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  void logWarning(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    _dispatch(
      level: FluentLogLevel.warning,
      loggyLevel: LogLevel.warning,
      message: message,
      error: error,
      stackTrace: stackTrace,
      metadata: metadata,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  void logError(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    _dispatch(
      level: FluentLogLevel.error,
      loggyLevel: LogLevel.error,
      message: message,
      error: error,
      stackTrace: stackTrace,
      metadata: metadata,
    );
  }

  void _dispatch({
    required FluentLogLevel level,
    required LogLevel loggyLevel,
    required dynamic message,
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    if (level.index < _minLevel.index) return;

    final loggy = _loggy;
    if (loggy != null) {
      final consoleMessage = metadata != null && metadata.isNotEmpty
          ? '$message | metadata: $metadata'
          : message;
      loggy.log(loggyLevel, consoleMessage, error, stackTrace);
    }

    if (_observers.isNotEmpty) {
      final record = FluentLogRecord(
        level: level,
        message: message,
        timestamp: DateTime.now(),
        loggerName: _loggerName,
        error: error,
        stackTrace: stackTrace,
        metadata: metadata,
      );
      for (final observer in _observers) {
        try {
          observer.onLog(record);
        } on Object {
          // Never allow a failing telemetry observer to crash the app.
        }
      }
    }
  }
}
