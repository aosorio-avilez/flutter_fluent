## 2.0.0

- **BREAKING**: Upgraded minimum SDK to Dart `^3.14.0` and Flutter `>=3.50.0` with `material_ui: ^1.12.0` and `cupertino_ui: ^1.1.7`.
- **BREAKING**: Updated `fluent_localization_api` dependency to `^2.0.0`.
- Added per-key `fallbackLocale` dictionary resolution across `path` and `additionalPaths`.
- Added pluralization support (`getPlural`, `translatePlural`, `context.trPlural`, `translatePluralWithoutContext`) and plural method generation in `LocalizationGenerator`.
- Added context-free translations (`translateWithoutContext`, `translatePluralWithoutContext`) and reactive locale management (`currentLocale`, `localeListenable`, `setLocale`).
- Added `additionalPaths` multi-directory merging for modular packages.
- Added `--validate-all` flag to `fluent_localization:generate` CLI to verify key parity across all locale JSON files.
- Enabled `public_member_api_docs: true` with 100% dartdoc coverage and updated `README.md` and `example/`.

## 1.9.1

- Performance optimizations for small JSON payloads and Isolate threshold tuning.
