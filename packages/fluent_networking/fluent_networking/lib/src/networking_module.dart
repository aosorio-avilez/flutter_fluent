import 'package:dio/dio.dart';
import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:fluent_networking/fluent_networking.dart';
import 'package:fluent_networking/src/interceptors/networking_cache_interceptor.dart';
import 'package:fluent_networking/src/interceptors/networking_curl_interceptor.dart';
import 'package:fluent_networking/src/interceptors/networking_log_interceptor.dart';
import 'package:fluent_networking/src/interceptors/networking_retry_interceptor.dart';
import 'package:fluent_networking/src/networking_api_impl.dart';

/// Registers and configures Dio, interceptors, and [NetworkingApi].
class NetworkingModule extends FluentModule {
  /// Creates a [NetworkingModule] with the given [config].
  const new({required this.config});

  /// Networking configuration applied to the registered [Dio] instance.
  final NetworkingConfig config;

  @override
  void onCreate(Registry registry) {
    registry
      ..registerLazySingleton<NetworkingCacheInterceptor>(
        (it) => NetworkingCacheInterceptor(),
      )
      ..registerLazySingleton<Dio>((it) {
        final dio = Dio(
          BaseOptions(
            baseUrl: config.baseUrl,
            connectTimeout: config.connectTimeout,
            receiveTimeout: config.receiveTimeout,
            sendTimeout: config.sendTimeout,
            headers: config.headers.isEmpty ? null : config.headers,
          ),
        );

        if (config.interceptors.isNotEmpty) {
          dio.interceptors.addAll(config.interceptors);
        }

        if (config.dioInterceptors.isNotEmpty) {
          dio.interceptors.addAll(config.dioInterceptors);
        }

        if (config.enableLog &&
            !const bool.fromEnvironment('dart.vm.product')) {
          final logger = it.isRegistered<LoggerApi>() ? it<LoggerApi>() : null;
          dio.interceptors.add(
            NetworkingLogInterceptor(
              logger: logger,
              sensitiveHeaders: config.sensitiveHeaders,
              sensitiveBodyKeys: config.sensitiveBodyKeys,
              sensitiveQueryParams: config.sensitiveQueryParams,
            ),
          );
        }

        if (config.enableCurlLog &&
            !const bool.fromEnvironment('dart.vm.product')) {
          final logger = it.isRegistered<LoggerApi>() ? it<LoggerApi>() : null;
          dio.interceptors.add(
            NetworkingCurlInterceptor(
              logger: logger,
              sensitiveHeaders: config.sensitiveHeaders,
              sensitiveBodyKeys: config.sensitiveBodyKeys,
              sensitiveQueryParams: config.sensitiveQueryParams,
            ),
          );
        }

        dio.interceptors
          ..add(it<NetworkingCacheInterceptor>())
          ..add(
            NetworkingRetryInterceptor(
              dio: dio,
              globalRetryConfig: config.retryConfig,
            ),
          );

        return dio;
      })
      ..registerLazySingleton<NetworkingApi>(
        (it) => NetworkingApiImpl(it(), it<NetworkingCacheInterceptor>()),
      );
  }
}
