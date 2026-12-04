import 'package:fluent_logger_api/fluent_logger_api.dart';

/// A [LoggerApi] implementation that does nothing.
///
/// Used to eliminate all runtime overhead from logging calls when logging
/// is disabled (via configuration or production environment without observers).
class NoOpLoggerApiImpl extends LoggerApi {
  /// Creates a [NoOpLoggerApiImpl].
  const new();

  @override
  @pragma('vm:prefer-inline')
  void logDebug(dynamic message, {Map<String, Object?>? metadata}) {
    // Do nothing
  }

  @override
  @pragma('vm:prefer-inline')
  void logError(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    // Do nothing
  }

  @override
  @pragma('vm:prefer-inline')
  void logInfo(dynamic message, {Map<String, Object?>? metadata}) {
    // Do nothing
  }

  @override
  @pragma('vm:prefer-inline')
  void logWarning(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {
    // Do nothing
  }
}
