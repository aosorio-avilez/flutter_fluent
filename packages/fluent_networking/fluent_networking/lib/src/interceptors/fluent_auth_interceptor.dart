import 'package:dio/dio.dart';

/// A [QueuedInterceptor] that attaches bearer tokens to outgoing requests and
/// automatically refreshes expired tokens on `401 Unauthorized` responses.
///
/// Using [QueuedInterceptor] ensures concurrent `401` responses are serialized
/// so [refreshToken] is only invoked once while pending requests wait.
class FluentAuthInterceptor extends QueuedInterceptor {
  /// Creates a [FluentAuthInterceptor].
  new({
    required this.getAccessToken,
    required this.refreshToken,
    Dio? dio,
    this.onRefreshFailed,
    this.headerName = 'Authorization',
    this.formatHeader,
  }) : _dio = dio ?? Dio();

  /// Returns the current access token, or `null` if unauthenticated.
  final Future<String?> Function() getAccessToken;

  /// Refreshes the access token and returns the new token, or `null` if
  /// refreshing failed.
  final Future<String?> Function() refreshToken;

  /// Optional callback invoked when [refreshToken] fails or returns `null`.
  final void Function()? onRefreshFailed;

  /// HTTP header name used for authentication. Defaults to `'Authorization'`.
  final String headerName;

  /// Formats the token into the header value. Defaults to `'Bearer $token'`.
  final String Function(String token)? formatHeader;

  final Dio _dio;

  static const _extraAuthRetried = 'fluent_auth_retried';

  String _buildHeader(String token) =>
      formatHeader != null ? formatHeader!(token) : 'Bearer $token';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!options.headers.containsKey(headerName)) {
      final token = await getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers[headerName] = _buildHeader(token);
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = options.extra[_extraAuthRetried] == true;

    if (!isUnauthorized || alreadyRetried) {
      return handler.next(err);
    }

    try {
      final newToken = await refreshToken();
      if (newToken == null || newToken.isEmpty) {
        onRefreshFailed?.call();
        return handler.next(err);
      }

      options.headers[headerName] = _buildHeader(newToken);
      options.extra[_extraAuthRetried] = true;

      final response = await _dio.fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    } on Object {
      onRefreshFailed?.call();
      return handler.next(err);
    }
  }
}
