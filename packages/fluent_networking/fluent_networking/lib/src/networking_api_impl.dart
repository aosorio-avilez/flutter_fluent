import 'package:dio/dio.dart' hide ResponseDecoder;
import 'package:fluent_networking/fluent_networking.dart';
import 'package:fluent_networking/src/interceptors/networking_cache_interceptor.dart';
import 'package:fluent_networking/src/interceptors/networking_retry_interceptor.dart';

/// Default [NetworkingApi] implementation backed by [Dio].
class NetworkingApiImpl extends NetworkingApi {
  /// Creates a [NetworkingApiImpl].
  new(this._httpClient, [this._cacheInterceptor]);

  final Dio _httpClient;
  final NetworkingCacheInterceptor? _cacheInterceptor;

  @override
  Future<ResponseResult<T>> get<T>(
    String url, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ResponseDecoder<T>? decoder,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  }) {
    return _execute(
      () => _httpClient.get<dynamic>(
        url,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _mergeOptions(options, retryConfig, cacheConfig),
      ),
      decoder: decoder,
    );
  }

  @override
  Future<ResponseResult<T>> post<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ResponseDecoder<T>? decoder,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  }) {
    return _execute(
      () => _httpClient.post<dynamic>(
        url,
        data: body,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        options: _mergeOptions(options, retryConfig, cacheConfig),
      ),
      decoder: decoder,
    );
  }

  @override
  Future<ResponseResult<T>> put<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ResponseDecoder<T>? decoder,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  }) {
    return _execute(
      () => _httpClient.put<dynamic>(
        url,
        data: body,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        options: _mergeOptions(options, retryConfig, cacheConfig),
      ),
      decoder: decoder,
    );
  }

  @override
  Future<ResponseResult<T>> patch<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ResponseDecoder<T>? decoder,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  }) {
    return _execute(
      () => _httpClient.patch<dynamic>(
        url,
        data: body,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        options: _mergeOptions(options, retryConfig, cacheConfig),
      ),
      decoder: decoder,
    );
  }

  @override
  Future<ResponseResult<T>> delete<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ResponseDecoder<T>? decoder,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  }) {
    return _execute(
      () => _httpClient.delete<dynamic>(
        url,
        data: body,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _mergeOptions(options, retryConfig, cacheConfig),
      ),
      decoder: decoder,
    );
  }

  @override
  Future<ResponseResult<T>> download<T>(
    String url,
    dynamic savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  }) {
    return _execute(
      () => _httpClient.download(
        url,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _mergeOptions(options, retryConfig, cacheConfig),
      ),
    );
  }

  @override
  void clearCache() {
    _cacheInterceptor?.clear();
  }

  @override
  void invalidateCache(String key) {
    _cacheInterceptor?.invalidate(key);
  }

  Options _mergeOptions(
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  ) {
    if (retryConfig == null && cacheConfig == null) return options ?? Options();

    final effectiveOptions = options ?? Options();
    final effectiveExtra = effectiveOptions.extra;
    final extra = effectiveExtra != null
        ? Map<String, dynamic>.from(effectiveExtra)
        : <String, dynamic>{};

    if (retryConfig != null) {
      extra[NetworkingRetryInterceptor.extraRetryConfig] = retryConfig;
    }

    if (cacheConfig != null) {
      extra[NetworkingCacheInterceptor.extraCacheConfig] = cacheConfig;
    }

    return effectiveOptions.copyWith(extra: extra);
  }

  Future<ResponseResult<T>> _execute<T>(
    Future<Response<dynamic>> Function() call, {
    ResponseDecoder<T>? decoder,
  }) async {
    try {
      final response = await call();
      final dynamic data = response.data;
      if (decoder != null) {
        return Success<T>(decoder(data));
      }
      if (data == null && null is T) {
        return Success(null as T);
      }
      return Success(data as T);
    } on DioException catch (e) {
      return Failure(_mapDioError(e));
    } on Object catch (e) {
      return Failure(HttpError(message: 'Unexpected Error: $e'));
    }
  }

  HttpError _mapDioError(DioException e) {
    var msg = e.message ?? 'Unknown network error';
    final dynamic errorData = e.response?.data;

    if (errorData is Map) {
      final msgData = errorData['message'];
      if (msgData != null) {
        msg = msgData.toString();
      }
    }

    final type = switch (e.type) {
      DioExceptionType.badResponse => HttpErrorType.badResponse,
      DioExceptionType.connectionTimeout => HttpErrorType.connectionTimeout,
      DioExceptionType.sendTimeout => HttpErrorType.sendTimeout,
      DioExceptionType.receiveTimeout => HttpErrorType.receiveTimeout,
      DioExceptionType.connectionError => HttpErrorType.connectionError,
      DioExceptionType.cancel => HttpErrorType.cancel,
      DioExceptionType.badCertificate => HttpErrorType.badCertificate,
      DioExceptionType.transformTimeout => HttpErrorType.receiveTimeout,
      DioExceptionType.unknown => HttpErrorType.unknown,
    };

    return HttpError(
      code: e.response?.statusCode,
      message: msg,
      data: errorData,
      type: type,
    );
  }
}
