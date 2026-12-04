import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:flutter_fluent_logger/src/api/logger_api_impl.dart';
import 'package:loggy/loggy.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockLoggy extends Mock implements Loggy;

class _ThrowingObserver extends LogObserver {
  @override
  void onLog(FluentLogRecord record) {
    throw StateError('observer failure');
  }
}

class _CollectingObserver extends LogObserver {
  new(this.records);
  final List<FluentLogRecord> records;

  @override
  void onLog(FluentLogRecord record) => records.add(record);
}

void main() {
  late MockLoggy mockLoggy;
  late LoggerApi loggerApi;

  setUp(() {
    mockLoggy = MockLoggy();
    loggerApi = LoggerApiImpl(mockLoggy);
  });

  test('verify logDebug delegation', () {
    loggerApi.logDebug('debug message');
    verify(() => mockLoggy.log(LogLevel.debug, 'debug message')).called(1);
  });

  test('verify logError delegation', () {
    final stack = StackTrace.current;
    final err = Exception('boom');
    loggerApi.logError('error message');
    verify(() => mockLoggy.log(LogLevel.error, 'error message')).called(1);

    loggerApi.logError('error with stack', error: err, stackTrace: stack);
    verify(() => mockLoggy.log(LogLevel.error, 'error with stack', err, stack))
        .called(1);
  });

  test('verify logInfo delegation', () {
    loggerApi.logInfo('info message', metadata: const {'k': 'v'});
    verify(
      () => mockLoggy.log(LogLevel.info, 'info message | metadata: {k: v}'),
    ).called(1);
  });

  test('verify logWarning delegation', () {
    final stack = StackTrace.current;
    loggerApi.logWarning('warning message');
    verify(() => mockLoggy.log(LogLevel.warning, 'warning message')).called(1);

    loggerApi.logWarning('warning with stack', stackTrace: stack);
    verify(
      () => mockLoggy.log(LogLevel.warning, 'warning with stack', null, stack),
    ).called(1);
  });

  test('isolates failing observers and notifies healthy observers', () {
    final collected = <FluentLogRecord>[];
    LoggerApiImpl(
      null,
      observers: [_ThrowingObserver(), _CollectingObserver(collected)],
      loggerName: 'Auth',
    ).logWarning('token expiring');

    expect(collected, hasLength(1));
    expect(collected.first.loggerName, 'Auth');
    expect(collected.first.level, FluentLogLevel.warning);
  });
}
