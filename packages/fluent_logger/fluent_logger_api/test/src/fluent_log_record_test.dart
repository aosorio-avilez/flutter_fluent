import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:test/test.dart';

class _TestObserver extends LogObserver {
  const new(this.records);

  final List<FluentLogRecord> records;

  @override
  void onLog(FluentLogRecord record) {
    records.add(record);
  }
}

class _TestLogger extends LoggerApi {
  const new();

  @override
  void logDebug(dynamic message, {Map<String, Object?>? metadata}) {}

  @override
  void logError(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {}

  @override
  void logInfo(dynamic message, {Map<String, Object?>? metadata}) {}

  @override
  void logWarning(
    dynamic message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? metadata,
  }) {}
}

void main() {
  group('fluent_logger_api contracts', () {
    test('FluentLogLevel exposes ordered severity values', () {
      expect(FluentLogLevel.values, [
        FluentLogLevel.debug,
        FluentLogLevel.info,
        FluentLogLevel.warning,
        FluentLogLevel.error,
      ]);
      expect(
        FluentLogLevel.error.index,
        greaterThan(FluentLogLevel.warning.index),
      );
    });

    test('FluentLogRecord stores structured fields and optional metadata', () {
      final now = DateTime.utc(2026, 12, 4);
      final stack = StackTrace.current;
      final error = StateError('boom');
      final record = FluentLogRecord(
        level: FluentLogLevel.error,
        message: 'Operation failed',
        timestamp: now,
        loggerName: 'Checkout',
        error: error,
        stackTrace: stack,
        metadata: const {'orderId': 42},
      );

      expect(record.level, FluentLogLevel.error);
      expect(record.message, 'Operation failed');
      expect(record.timestamp, now);
      expect(record.loggerName, 'Checkout');
      expect(record.error, error);
      expect(record.stackTrace, stack);
      expect(record.metadata, const {'orderId': 42});
    });

    test('LogObserver receives emitted FluentLogRecord', () {
      const logger = _TestLogger();
      expect(logger, isA<LoggerApi>());

      final records = <FluentLogRecord>[];
      final observer = _TestObserver(records);
      final record = FluentLogRecord(
        level: FluentLogLevel.info,
        message: 'hello',
        timestamp: DateTime.now(),
      );

      observer.onLog(record);

      expect(records, hasLength(1));
      expect(records.first.message, 'hello');
    });
  });
}
