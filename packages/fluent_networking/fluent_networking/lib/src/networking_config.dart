import 'package:fluent_networking/fluent_networking.dart';

/// Configuration for the Fluent networking client and its interceptors.
class NetworkingConfig {
  /// Creates a [NetworkingConfig].
  const new({
    this.baseUrl = '',
    this.interceptors = const [],
    this.dioInterceptors = const [],
    this.enableLog = false,
    this.enableCurlLog = false,
    this.sensitiveHeaders = const {},
    this.sensitiveBodyKeys = const {},
    this.sensitiveQueryParams = const {},
    this.retryConfig,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
    this.sendTimeout,
    this.headers = const {},
  });

  /// Base URL prepended to relative request paths.
  final String baseUrl;

  /// Custom [NetworkingInterceptor] instances applied to every request.
  final List<NetworkingInterceptor> interceptors;

  /// Additional Dio [Interceptor] instances (such as [FluentAuthInterceptor]).
  final List<Interceptor> dioInterceptors;

  /// Enables structured request/response logging in non-product builds.
  final bool enableLog;

  /// Enables cURL command logging in non-product builds.
  final bool enableCurlLog;

  /// Header names to redact in logs.
  final Set<String> sensitiveHeaders;

  /// JSON body keys to redact in logs.
  final Set<String> sensitiveBodyKeys;

  /// Query parameter names to redact in logs.
  final Set<String> sensitiveQueryParams;

  /// Global retry configuration used when no per-request [RetryConfig] is set.
  final RetryConfig? retryConfig;

  /// Connection timeout. Defaults to `15` seconds.
  final Duration connectTimeout;

  /// Receive timeout. Defaults to `15` seconds.
  final Duration receiveTimeout;

  /// Optional send timeout.
  final Duration? sendTimeout;

  /// Default headers attached to every request.
  final Map<String, dynamic> headers;
}
