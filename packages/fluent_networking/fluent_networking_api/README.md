# fluent_networking_api

Core networking contracts, typed `ResponseResult` algebraic types, and
retry/cache configurations for the Fluent SDK ecosystem.

## Features (1.0.0)

- **`NetworkingApi`**: Abstract HTTP client contract with `queryParameters`, `cancelToken`, `onSendProgress`, typed `decoder`, `clearCache()`, and `invalidateCache(key)`.
- **`ResponseResult<T>` & `HttpErrorType`**: Sealed `Success<T>` / `Failure<T>` with `equatable: ^3.0.0` (`runtimeType` in `props`), `HttpErrorType`, and functional helpers (`when`, `fold`, `map`, `isSuccess`, `isFailure`, `dataOrNull`, `errorOrNull`).
- **`RetryConfig`**: Configurable `maxRetries`, `retryInterval`, `exponentialBackoff`, `maxRetryInterval`, `useJitter`, and `respectRetryAfter` (`429`).
- **`CacheConfig`**: Per-request cache `duration`, `forceRefresh`, and custom `key`.

## Installation

```yaml
dependencies:
  fluent_networking_api: ^1.0.0
```
