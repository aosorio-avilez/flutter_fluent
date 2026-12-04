import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:fluent_networking_api/fluent_networking_api.dart';

/// Interceptor that retries a failed request based on the [RetryConfig].
class NetworkingRetryInterceptor extends Interceptor {
  /// Creates a [NetworkingRetryInterceptor].
  new({required this.dio, this.globalRetryConfig, math.Random? random})
    : _random = random ?? math.Random();

  /// The [Dio] instance used to re-issue the request.
  final Dio dio;

  /// The global retry configuration to use if no per-request
  /// configuration is provided.
  final RetryConfig? globalRetryConfig;

  final math.Random _random;

  /// Key used to store the [RetryConfig] in [RequestOptions.extra].
  static const extraRetryConfig = 'retry_config';

  /// Key used to store the current retry count in [RequestOptions.extra].
  static const _extraRetryCount = 'retry_count';

  static const _idempotentMethods = {'GET', 'HEAD', 'PUT', 'DELETE', 'OPTIONS'};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final perRequestConfig = options.extra[extraRetryConfig] as RetryConfig?;
    final retryConfig = perRequestConfig ?? globalRetryConfig;

    if (retryConfig == null || !_shouldRetry(err, retryConfig)) {
      return super.onError(err, handler);
    }

    // Only retry non-idempotent methods (e.g. POST/PATCH) when explicitly
    // configured per-request, avoiding duplicate mutations globally.
    if (perRequestConfig == null &&
        !_idempotentMethods.contains(options.method.toUpperCase())) {
      return super.onError(err, handler);
    }

    // Do not retry requests with a finalized FormData body as Dio cannot
    // resend it.
    if (options.data is FormData && (options.data as FormData).isFinalized) {
      return super.onError(err, handler);
    }

    // If this request already has a retry count, it means it's already
    // being handled by a retry loop. We call super.onError to let the
    // original caller handle the failure.
    if (options.extra.containsKey(_extraRetryCount)) {
      return super.onError(err, handler);
    }

    var lastError = err;
    var currentRetryCount = 0;

    while (currentRetryCount < retryConfig.maxRetries) {
      currentRetryCount++;
      options.extra[_extraRetryCount] = currentRetryCount;

      final delay = _computeDelay(lastError, retryConfig, currentRetryCount);
      await Future<void>.delayed(delay);

      try {
        final response = await dio.fetch<dynamic>(options);
        return handler.resolve(response);
      } on DioException catch (e) {
        lastError = e;
        if (!_shouldRetry(e, retryConfig)) {
          break;
        }
      }
    }

    return super.onError(lastError, handler);
  }

  Duration _computeDelay(DioException err, RetryConfig config, int attempt) {
    if (config.respectRetryAfter && err.response?.statusCode == 429) {
      final header = err.response?.headers.value('retry-after');
      final seconds = header != null ? int.tryParse(header.trim()) : null;
      if (seconds != null && seconds >= 0) {
        return Duration(seconds: seconds);
      }
    }

    var baseMs = config.retryInterval.inMilliseconds;
    if (config.exponentialBackoff && attempt > 1) {
      final factor = 1 << math.min(attempt - 1, 10);
      baseMs = baseMs * factor;
    }

    final maxMs = config.maxRetryInterval?.inMilliseconds;
    if (maxMs != null && baseMs > maxMs) {
      baseMs = maxMs;
    }

    if (config.useJitter && baseMs > 0) {
      final jitter = (_random.nextDouble() * 0.5) * baseMs;
      baseMs = (baseMs + jitter).round();
      if (maxMs != null && baseMs > maxMs) {
        baseMs = maxMs;
      }
    }

    return Duration(milliseconds: baseMs);
  }

  bool _shouldRetry(DioException err, RetryConfig config) {
    final statusCode = err.response?.statusCode ?? 0;
    final isRetryableStatus =
        statusCode >= 500 || (config.respectRetryAfter && statusCode == 429);

    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.type == DioExceptionType.badResponse && isRetryableStatus);
  }
}
