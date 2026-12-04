# fluent_localization

Easy, fast JSON-based localization for Flutter with pluralization, per-key
fallback locales, dynamic locale switching, multi-path dictionary merging, and
type-safe key generation.

## Features (2.0.0)

- **Real `fallbackLocale` Dictionary**: Missing keys in the active locale automatically fall back per key to `fallbackLocale`.
- **Pluralization**: `translatePlural`, `context.trPlural`, `translatePluralWithoutContext`, and generated `count` methods from `zero` / `one` / `two` / `other` JSON maps.
- **Dynamic Locale Switching**: Reactive `localeListenable`, `currentLocale`, and `setLocale(Locale)` without app restarts.
- **Context-Free Translations**: `translateWithoutContext` and `translatePluralWithoutContext` for services, ViewModels, and notifications.
- **Multi-Path Merging (`additionalPaths`)**: Merge modular package translation directories in order after `path`.
- **CLI Generator & Validator**: `dart run fluent_localization:generate --validate-all` verifies key parity across all locale JSON files.

## Installation

```yaml
dependencies:
  fluent_localization: ^2.0.0
```

## Quick Start

```dart
await Fluent.build([
  const LocalizationModule(initialLocale: Locale('en')),
]);

final api = Fluent.get<LocalizationApi>();

ValueListenableBuilder<Locale?>(
  valueListenable: api.localeListenable,
  builder: (context, locale, _) {
    return MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('es')],
      localizationsDelegates: api.getDelegates(
        const [Locale('en'), Locale('es')],
        defaultLocale: locale,
        fallbackLocale: const Locale('en'),
        additionalPaths: const ['packages/auth/assets/languages'],
      ),
      home: const HomePage(),
    );
  },
);
```

### Plurals & Context-Free Usage

```json
{
  "items": {
    "zero": "No items",
    "one": "1 item",
    "other": "{count} items"
  }
}
```

```dart
Text(context.trPlural('items', 3)); // "3 items"
Text(context.loc.items(count: 1));  // "1 item" (generated)

final message = Fluent.get<LocalizationApi>().translateWithoutContext('welcome');
```

### CLI Generator

```bash
dart run fluent_localization:generate \
  --input=assets/languages \
  --output=lib/localization_keys.g.dart \
  --base-locale=en \
  --validate-all
```

## Migration from `1.x` to `2.0.0`

- Requires Dart `^3.14.0` and Flutter `>=3.50.0`.
- Uses `material_ui: ^1.12.0` and `cupertino_ui: ^1.1.7` instead of legacy `flutter/material.dart` / `flutter/cupertino.dart`.
- `LocalizationApi` now includes `currentLocale`, `localeListenable`, `setLocale`, `translatePlural`, `translateWithoutContext`, and `translatePluralWithoutContext`.
