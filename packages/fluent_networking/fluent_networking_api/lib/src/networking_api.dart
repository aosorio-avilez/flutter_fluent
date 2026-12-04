import 'package:dio/dio.dart';
import 'package:fluent_networking_api/src/cache_config.dart';
import 'package:fluent_networking_api/src/response_result.dart';
import 'package:fluent_networking_api/src/retry_config.dart';

/// Function signature for decoding raw response payloads into type [T].
typedef ResponseDecoder<T> = T Function(dynamic data);

/// Interface defining the public contract for Fluent networking operations.
abstract class NetworkingApi {
  /// Creates a [NetworkingApi].
  const new();

  /// Makes a GET request to [url] with optional [queryParameters],
  /// [cancelToken], [decoder], [options], [retryConfig], and [cacheConfig].
  Future<ResponseResult<T>> get<T>(
    String url, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ResponseDecoder<T>? decoder,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  });

  /// Makes a POST request to [url] with an optional [body], [queryParameters],
  /// [cancelToken], [onSendProgress], [decoder], [options], [retryConfig], and
  /// [cacheConfig].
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
  });

  /// Makes a PATCH request to [url] with an optional [body], [queryParameters],
  /// [cancelToken], [onSendProgress], [decoder], [options], [retryConfig], and
  /// [cacheConfig].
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
  });

  /// Makes a PUT request to [url] with an optional [body], [queryParameters],
  /// [cancelToken], [onSendProgress], [decoder], [options], [retryConfig], and
  /// [cacheConfig].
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
  });

  /// Makes a DELETE request to [url] with an optional [body],
  /// [queryParameters], [cancelToken], [decoder], [options], [retryConfig], and
  /// [cacheConfig].
  Future<ResponseResult<T>> delete<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ResponseDecoder<T>? decoder,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  });

  /// Downloads a file or binary from [url] and saves it to [savePath].
  Future<ResponseResult<T>> download<T>(
    String url,
    dynamic savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    RetryConfig? retryConfig,
    CacheConfig? cacheConfig,
  });

  /// Clears all entries from the in-memory HTTP response cache.
  void clearCache();

  /// Invalidates a specific cached entry identified by [key].
  void invalidateCache(String key);
}
