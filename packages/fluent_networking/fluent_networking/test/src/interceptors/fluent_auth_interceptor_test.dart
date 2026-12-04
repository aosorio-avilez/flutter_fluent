import 'package:dio/dio.dart';
import 'package:fluent_networking/fluent_networking.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockDio extends Mock implements Dio;

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler;

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler;

class FakeRequestOptions extends Fake implements RequestOptions;

class FakeDioException extends Fake implements DioException;

void main() {
  setUpAll(() {
    registerFallbackValue(FakeRequestOptions());
    registerFallbackValue(FakeDioException());
    registerFallbackValue(Response<dynamic>(requestOptions: RequestOptions()));
  });

  group('FluentAuthInterceptor', () {
    test(
      'attaches Authorization header on request when token is present',
      () async {
        final interceptor = FluentAuthInterceptor(
          getAccessToken: () async => 'abc123',
          refreshToken: () async => null,
        );
        final options = RequestOptions(path: '/profile');
        final handler = MockRequestInterceptorHandler();
        when(() => handler.next(any())).thenReturn(null);

        await interceptor.onRequest(options, handler);

        expect(options.headers['Authorization'], 'Bearer abc123');
        verify(() => handler.next(options)).called(1);
      },
    );

    test('refreshes token on 401 and retries request via Dio', () async {
      final mockDio = MockDio();
      var refreshCalls = 0;
      final interceptor = FluentAuthInterceptor(
        dio: mockDio,
        getAccessToken: () async => 'expired',
        refreshToken: () async {
          refreshCalls++;
          return 'fresh_token';
        },
      );

      final options = RequestOptions(path: '/secure');
      final response401 = Response<dynamic>(
        requestOptions: options,
        statusCode: 401,
      );
      final err = DioException(
        requestOptions: options,
        response: response401,
        type: DioExceptionType.badResponse,
      );

      when(() => mockDio.fetch<dynamic>(any())).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: {'ok': true},
        ),
      );

      final handler = MockErrorInterceptorHandler();
      when(() => handler.resolve(any())).thenReturn(null);

      await interceptor.onError(err, handler);

      expect(refreshCalls, 1);
      expect(options.headers['Authorization'], 'Bearer fresh_token');
      verify(() => mockDio.fetch<dynamic>(options)).called(1);
      verify(() => handler.resolve(any())).called(1);
    });

    test('invokes onRefreshFailed when refresh returns null', () async {
      var failedCalled = false;
      final interceptor = FluentAuthInterceptor(
        getAccessToken: () async => 'expired',
        refreshToken: () async => null,
        onRefreshFailed: () => failedCalled = true,
      );

      final options = RequestOptions(path: '/secure');
      final err = DioException(
        requestOptions: options,
        response: Response<dynamic>(requestOptions: options, statusCode: 401),
        type: DioExceptionType.badResponse,
      );

      final handler = MockErrorInterceptorHandler();
      when(() => handler.next(any())).thenReturn(null);

      await interceptor.onError(err, handler);

      expect(failedCalled, isTrue);
      verify(() => handler.next(err)).called(1);
    });
  });
}
