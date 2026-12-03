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
      expect(a.props, equals([42]));
      expect(a, isNot(equals(c)));
    });

    test('Failure and HttpError support value equality, props, and const', () {
      const error1 = HttpError(code: 404, message: 'Not found', data: 'x');
      const error2 = HttpError(code: 404, message: 'Not found', data: 'x');
      const error3 = HttpError(code: 500, message: 'Server error');
      const failure1 = Failure<String>(error1);
      const failure2 = Failure<String>(error2);
      const failure3 = Failure<String>(error3);

      expect(error1, equals(error2));
      expect(error1.props, equals([404, 'Not found', 'x']));
      expect(error3.props, equals([500, 'Server error', null]));
      expect(failure1, equals(failure2));
      expect(failure1.props, equals([error1]));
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
      );

      expect(cache1.props, equals([const Duration(minutes: 5), false, null]));
      expect(
        cache2.props,
        equals([const Duration(minutes: 10), true, 'custom']),
      );
      expect(cache1, isNot(equals(cache2)));
      expect(retry1.props, equals([3, const Duration(seconds: 2)]));
      expect(retry2.props, equals([5, const Duration(seconds: 1)]));
      expect(retry1, isNot(equals(retry2)));
    });
  });
}
