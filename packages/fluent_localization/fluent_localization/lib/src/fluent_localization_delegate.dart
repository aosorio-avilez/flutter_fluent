import 'package:fluent_localization/src/fluent_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A [LocalizationsDelegate] for [FluentLocalization].
///
/// Loads [FluentLocalization] instances based on the current locale, with
/// support for [fallbackLocale], [additionalPaths], and an optional [onLoaded]
/// callback used to keep context-free translations in sync.
class FluentLocalizationDelegate
    extends LocalizationsDelegate<FluentLocalization> {
  /// Creates a [FluentLocalizationDelegate].
  const new({
    this.supportedLocales = const [Locale('en')],
    this.path = defaultPath,
    this.additionalPaths = const [],
    this.locale,
    this.fallbackLocale,
    this.assetBundle,
    this.onLoaded,
  });

  /// The list of locales that this delegate can provide localizations for.
  final List<Locale> supportedLocales;

  /// The primary path to the localization JSON files.
  final String path;

  /// Additional asset directories merged in order after [path].
  final List<String> additionalPaths;

  /// An optional specific locale to load, overriding the system locale.
  final Locale? locale;

  /// An optional dictionary fallback locale consulted for missing keys.
  final Locale? fallbackLocale;

  /// An optional asset bundle to load localization files from.
  final AssetBundle? assetBundle;

  /// Optional callback invoked after a [FluentLocalization] finishes loading.
  final ValueChanged<FluentLocalization>? onLoaded;

  @override
  bool isSupported(Locale locale) {
    for (final supported in supportedLocales) {
      if (supported.languageCode == locale.languageCode &&
          (supported.countryCode == null ||
              supported.countryCode == locale.countryCode)) {
        return true;
      }
    }
    return false;
  }

  @override
  Future<FluentLocalization> load(Locale locale) async {
    final effectiveLocale = this.locale ?? locale;

    final localization = FluentLocalization(
      locale: effectiveLocale,
      fallbackLocale: fallbackLocale,
      path: path,
      additionalPaths: additionalPaths,
      bundle: assetBundle,
    );

    await localization.load();
    onLoaded?.call(localization);

    return localization;
  }

  @override
  bool shouldReload(FluentLocalizationDelegate old) {
    return old.path != path ||
        old.locale != locale ||
        old.fallbackLocale != fallbackLocale ||
        !listEquals(old.additionalPaths, additionalPaths) ||
        !listEquals(old.supportedLocales, supportedLocales);
  }
}
