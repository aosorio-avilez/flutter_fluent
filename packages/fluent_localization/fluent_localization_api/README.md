# fluent_localization_api

Core localization contracts and typed APIs for the Fluent SDK ecosystem.

Provides the abstract `LocalizationApi` interface used to decouple application
features and modular packages from concrete localization implementations.

## Features (2.0.0)

- **Context-Aware & Context-Free Translation**: `translate` and `translateWithoutContext` with `{placeholder}` argument substitution.
- **Pluralization**: `translatePlural` and `translatePluralWithoutContext` with automatic `{count}` interpolation.
- **Dynamic Locale Switching**: `currentLocale`, reactive `localeListenable`, and `setLocale(Locale)`.
- **Fallback & Multi-Path Delegates**: `getDelegates` supports `fallbackLocale` and `additionalPaths` for modular apps.

## Installation

```yaml
dependencies:
  fluent_localization_api: ^2.0.0
```

## Migration from `1.0.x` to `2.0.0`

- Custom implementations of `LocalizationApi` must now implement:
  - `currentLocale`, `localeListenable`, `setLocale(Locale)`
  - `translatePlural`, `translateWithoutContext`, `translatePluralWithoutContext`
  - Updated `getDelegates` signature (`fallbackLocale`, `additionalPaths`).
- Requires Dart `^3.14.0` and Flutter `>=3.50.0`.
