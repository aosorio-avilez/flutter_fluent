import 'package:flutter_fluent_logger/flutter_fluent_logger.dart';
import 'package:test/test.dart';

void main() {
  group('InMemoryLogBuffer', () {
    test('retains records up to maxEntries and evicts oldest', () {
      final buffer = InMemoryLogBuffer(maxEntries: 2)
        ..onLog(
          FluentLogRecord(
            level: FluentLogLevel.info,
            message: 'one',
            timestamp: DateTime.now(),
          ),
        )
        ..onLog(
          FluentLogRecord(
            level: FluentLogLevel.warning,
            message: 'two',
            timestamp: DateTime.now(),
          ),
        )
        ..onLog(
          FluentLogRecord(
            level: FluentLogLevel.error,
            message: 'three',
            timestamp: DateTime.now(),
          ),
        );

      expect(buffer.records.map((r) => r.message), ['two', 'three']);

      buffer.clear();
      expect(buffer.records, isEmpty);
    });

    test('filters out records below minLevel', () {
      final buffer = InMemoryLogBuffer(minLevel: FluentLogLevel.warning)
        ..onLog(
          FluentLogRecord(
            level: FluentLogLevel.debug,
            message: 'ignored',
            timestamp: DateTime.now(),
          ),
        )
        ..onLog(
          FluentLogRecord(
            level: FluentLogLevel.error,
            message: 'kept',
            timestamp: DateTime.now(),
          ),
        );

      expect(buffer.records.map((r) => r.message), ['kept']);
    });
  });
}
