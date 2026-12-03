## 0.5.1

* FIX: Implement `Equatable` on `ResponseResult`, `Success`, `Failure`, and `HttpError`, and add `const` constructor to `HttpError`.
* TEST: Added unit tests for `ResponseResult`, `HttpError`, `CacheConfig`, and `RetryConfig`.

## 0.5.0

* FEAT: Added `download` method signature to `NetworkingApi` contract with optional `ProgressCallback` support.

## 0.4.0

* **FEAT**: Add caching support to networking API.
* **FEAT**: (Consolidated) Add customizable retry configuration and policy.

## 0.3.0

* **FEAT**: Add customizable retry interceptor and configuration.

## 0.2.0

* Update version to 0.2.0

## 0.1.0

> **BREAKING CHANGE:** This version migrates response handling to Sealed Classes.

* **FEAT:** Defined `ResponseResult` as a `sealed class` for exhaustiveness checking.
* **REFACTOR:** Renamed/Removed old result classes (`Succeeded`, `Failed`, `Error`) in favor of `Success` and `Failure`.

## 0.0.4

* Dependency `fluent_sdk` was removed

## 0.0.3+1

* Removed sdk flutter dependency

## 0.0.3

* Removed flutter dependency

## 0.0.2

* Version of `fluent_sdk` was updated to v0.1.1
* Public APIs was documented

## 0.0.1

* Initial version.