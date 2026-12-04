## 1.0.0

- First stable `1.0.0` release of `fluent_networking`.
- Updated `dio` to `^5.11.0`, `equatable` to `^3.0.0`, and `fluent_networking_api` to `^1.0.0`.
- Added `queryParameters`, `cancelToken`, `onSendProgress`, typed `decoder`, `clearCache()`, and `invalidateCache(key)` in `NetworkingApiImpl`.
- Mapped `DioExceptionType` to `HttpErrorType` in `_mapDioError`.
- Extended `NetworkingConfig` with `connectTimeout`, `receiveTimeout`, `sendTimeout`, `headers`, and `dioInterceptors`.
- Added exponential backoff, randomized jitter, and `429 Retry-After` support to `NetworkingRetryInterceptor`.
- Added `FluentAuthInterceptor` (`QueuedInterceptor`) for concurrency-safe `401` token refresh.
- Enabled `public_member_api_docs: true` with 100% dartdoc coverage, regenerated `example/` for Flutter `3.50.1`, and updated `README.md`.

## 0.11.1

- Updated package metadata and repository links.
