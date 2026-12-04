# fluent_networking

Robust HTTP networking for Fluent SDK powered by `Dio`, featuring typed
decoders, exponential backoff retries with jitter and `429 Retry-After`,
LRU caching, and queued `401` token refresh.

## Features (1.0.0)

- **Typed `decoder` & Functional `ResponseResult<T>`**: Decode JSON payloads directly into models and handle results with `when`, `fold`, `map`, `dataOrNull`, and `errorOrNull`.
- **`CancelToken`, `queryParameters`, & `onSendProgress`**: Full request cancellation, query serialization, and upload/download progress tracking.
- **Cache Control**: `clearCache()` and `invalidateCache(key)` alongside `CacheConfig`.
- **Resilient Retries**: `RetryConfig` supports `exponentialBackoff`, `maxRetryInterval`, `useJitter`, and `respectRetryAfter` for HTTP `429`.
- **Queued Auth Refresh (`FluentAuthInterceptor`)**: Serializes concurrent `401` refreshes via Dio's `QueuedInterceptor` and retries failed requests automatically.
- **Configurable Timeouts & Headers**: `connectTimeout`, `receiveTimeout`, `sendTimeout`, `headers`, and `dioInterceptors` in `NetworkingConfig`.

## Installation

```yaml
dependencies:
  fluent_networking: ^1.0.0
```

## Quick Start

```dart
await Fluent.build([
  NetworkingModule(
    config: NetworkingConfig(
      baseUrl: 'https://api.example.com',
      connectTimeout: const Duration(seconds: 10),
      headers: const {'Accept': 'application/json'},
      retryConfig: const RetryConfig(
        maxRetries: 3,
        exponentialBackoff: true,
        useJitter: true,
      ),
      dioInterceptors: [
        FluentAuthInterceptor(
          getAccessToken: () async => tokenStore.accessToken,
          refreshToken: () async => tokenStore.refresh(),
        ),
      ],
    ),
  ),
]);

final api = Fluent.get<NetworkingApi>();
final cancelToken = CancelToken();

final result = await api.get<User>(
  '/users/1',
  queryParameters: {'include': 'profile'},
  cancelToken: cancelToken,
  decoder: (data) => User.fromJson(data as Map<String, dynamic>),
);

result.when(
  success: (user) => print(user.name),
  failure: (error) => print('${error.type}: ${error.message}'),
);
```
