import 'package:flutter_fluent_logger/flutter_fluent_logger.dart';
import 'package:flutter_fluent_logger/src/api/logger_api_impl.dart';
import 'package:flutter_fluent_logger/src/api/no_op_logger_api_impl.dart';
import 'package:loggy/loggy.dart';
import 'package:test/test.dart';

void main() {
  test('verify logger module registration', () async {
    // Arrange
    const config = LoggerConfig(enableLog: true);

    // Act
    await Fluent.build([const LoggerModule(config: config)]);
    addTearDown(Fluent.reset);

    // Assert
    expect(Fluent.get<Loggy>(), isA<Loggy>());
    expect(Fluent.get<LoggerApi>(), isA<LoggerApiImpl>());
  });

  test('verify logger module registration without config', () async {
    // Act
    await Fluent.build([const LoggerModule()]);
    addTearDown(Fluent.reset);

    // Assert
    expect(Fluent.get<LoggerApi>(), isA<NoOpLoggerApiImpl>());
  });

  test(
    'registers LoggerApiImpl when enableLog is false but observers exist',
    () async {
      final buffer = InMemoryLogBuffer();
      await Fluent.build([
        LoggerModule(
          config: LoggerConfig(
            observers: [buffer],
            minLevel: FluentLogLevel.warning,
          ),
        ),
      ]);
      addTearDown(Fluent.reset);

      final api = Fluent.get<LoggerApi>();
      expect(api, isA<LoggerApiImpl>());

      api
        ..logInfo('filtered out')
        ..logError('captured', metadata: const {'code': 500});

      expect(buffer.records, hasLength(1));
      expect(buffer.records.first.message, 'captured');
      expect(buffer.records.first.metadata, const {'code': 500});
    },
  );
}
