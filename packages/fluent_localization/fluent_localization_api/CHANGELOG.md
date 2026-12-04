## 2.0.0

- **BREAKING**: Upgraded minimum SDK to Dart `^3.14.0` and Flutter `>=3.50.0`.
- **BREAKING**: Extended `LocalizationApi` with:
  - `currentLocale`, `localeListenable`, and `setLocale(Locale)` for reactive locale switching.
  - `translatePlural` and `translatePluralWithoutContext` for pluralization support.
  - `translateWithoutContext` for translations outside widget `BuildContext`.
  - `fallbackLocale` and `additionalPaths` parameters on `getDelegates`.
- Added `const LocalizationApi()` constructor, `example/main.dart`, unit tests, and 100% `public_member_api_docs` coverage.

## 1.0.3

- Updated package metadata and repository links.

## 1.0.2

- Updated Dart/Flutter SDK constraints.

## 1.0.1

- Documentation improvements.

## 1.0.0

- Initial stable release of `fluent_localization_api`.
