## 1.0.0

- First stable `1.0.0` release of `fluent_networking_api`.
- Updated `dio` to `^5.11.0` and `equatable` to `^3.0.0` (including `runtimeType` in `ResponseResult` `props`).
- Added `HttpErrorType` enum on `HttpError` and functional extensions (`isSuccess`, `isFailure`, `dataOrNull`, `errorOrNull`, `when`, `fold`, `map`) on `ResponseResult<T>`.
- Extended `NetworkingApi` with `queryParameters`, `cancelToken`, `onSendProgress`, typed `decoder`, `clearCache()`, and `invalidateCache(key)`.
- Extended `RetryConfig` with `exponentialBackoff`, `maxRetryInterval`, `useJitter`, and `respectRetryAfter`.
- Enabled `public_member_api_docs: true`, added `example/main.dart`, `issue_tracker`, `topics`, and expanded unit tests.

## 0.5.1

- Updated package metadata and repository links.
