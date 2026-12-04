import 'package:fluent_networking_api/fluent_networking_api.dart';
import 'package:test/test.dart';

void main() {
  group('ResponseResult & HttpError', () {
    test('Success supports value equality, props, and const construction', () {
      const a = Success<int>(42);
      const b = Success<int>(42);
      const c = Success<int>(99);
      final d = Success<int>(int.parse('42'));

      expect(a, equals(b));
      expect(a, equals(d));
      expect(a.props, equals([a.runtimeType, 42]));
      expect(a, isNot(equals(c)));
    });

    test('Failure and HttpError support value equality, props, and const', () {
      const error1 = HttpError(
        code: 404,
        message: 'Not found',
        data: 'x',
        type: HttpErrorType.badResponse,
      );
      const error2 = HttpError(
        code: 404,
        message: 'Not found',
        data: 'x',
        type: HttpErrorType.badResponse,
      );
      const error3 = HttpError(code: 500, message: 'Server error');
      const failure1 = Failure<String>(error1);
      const failure2 = Failure<String>(error2);
      const failure3 = Failure<String>(error3);

      expect(error1, equals(error2));
      expect(
        error1.props,
        equals([404, 'Not found', 'x', HttpErrorType.badResponse]),
      );
      expect(
        error3.props,
        equals([500, 'Server error', null, HttpErrorType.unknown]),
      );
      expect(failure1, equals(failure2));
      expect(failure1.props, equals([failure1.runtimeType, error1]));
      expect(failure1, isNot(equals(failure3)));
    });

    test('CacheConfig and RetryConfig defaults, props, and equality', () {
      const cache1 = CacheConfig();
      const cache2 = CacheConfig(
        duration: Duration(minutes: 10),
        forceRefresh: true,
        key: 'custom',
      );
      const retry1 = RetryConfig();
      const retry2 = RetryConfig(
        maxRetries: 5,
        retryInterval: Duration(seconds: 1),
        exponentialBackoff: true,
        maxRetryInterval: Duration(seconds: 10),
        useJitter: true,
        respectRetryAfter: false,
      );

      expect(cache1.props, equals([const Duration(minutes: 5), false, null]));
      expect(
        cache2.props,
        equals([const Duration(minutes: 10), true, 'custom']),
      );
      expect(cache1, isNot(equals(cache2)));
      expect(
        retry1.props,
        equals([3, const Duration(seconds: 2), false, null, false, true]),
      );
      expect(
        retry2.props,
        equals([
          5,
          const Duration(seconds: 1),
          true,
          const Duration(seconds: 10),
          true,
          false,
        ]),
      );
      expect(retry1, isNot(equals(retry2)));
    });

    test('ResponseResultX functional helpers work for Success and Failure', () {
      const ResponseResult<int> ok = Success<int>(10);
      const ResponseResult<int> err = Failure<int>(
        HttpError(message: 'boom', type: HttpErrorType.connectionError),
      );

      expect(ok.isSuccess, isTrue);
      expect(ok.isFailure, isFalse);
      expect(ok.dataOrNull, 10);
      expect(ok.errorOrNull, isNull);

      expect(err.isSuccess, isFalse);
      expect(err.isFailure, isTrue);
      expect(err.dataOrNull, isNull);
      expect(err.errorOrNull?.type, HttpErrorType.connectionError);

      expect(ok.when(success: (d) => d * 2, failure: (_) => -1), 20);
      expect(
        err.when(success: (d) => d * 2, failure: (e) => e.message),
        'boom',
      );
      expect(ok.fold((_) => 'err', (d) => 'ok:$d'), 'ok:10');
      expect(err.fold((e) => 'err:${e.message}', (_) => 'ok'), 'err:boom');

      expect(ok.map((d) => '$d').dataOrNull, '10');
      expect(err.map((d) => '$d').errorOrNull?.message, 'boom');
    });
  });
}
