import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fluent_localization/fluent_localization.dart';
import 'package:fluent_localization/src/fluent_localization.dart';
import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

/// Default [LocalizationApi] implementation backed by [FluentLocalization].
class LocalizationApiImpl extends LocalizationApi {
  /// Creates a [LocalizationApiImpl].
  new({Locale? initialLocale})
    : _localeNotifier = ValueNotifier<Locale?>(initialLocale);

  final ValueNotifier<Locale?> _localeNotifier;
  FluentLocalization? _activeLocalization;

  @override
  Locale? get currentLocale =>
      _localeNotifier.value ?? _activeLocalization?.locale;

  @override
  ValueListenable<Locale?> get localeListenable => _localeNotifier;

  @override
  void setLocale(Locale locale) {
    _localeNotifier.value = locale;
  }

  @override
  List<LocalizationsDelegate<dynamic>> getDelegates(
    List<Locale> locales, {
    Locale? defaultLocale,
    Locale? fallbackLocale,
    String? path,
    List<String>? additionalPaths,
  }) {
    _localeNotifier.value ??= defaultLocale;

    return [
      FluentLocalizationDelegate(
        supportedLocales: locales,
        locale: _localeNotifier.value ?? defaultLocale,
        fallbackLocale: fallbackLocale,
        path: path ?? defaultPath,
        additionalPaths: additionalPaths ?? const [],
        onLoaded: (localization) {
          _activeLocalization = localization;
          _localeNotifier.value ??= localization.locale;
        },
      ),
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ];
  }

  @override
  String translate(
    BuildContext context,
    String key, {
    Map<String, String>? args,
  }) {
    final localization = FluentLocalization.of(context);
    if (localization == null) {
      _logMissingContext();
      return key;
    }

    _activeLocalization = localization;
    return localization.get(key, args: args);
  }

  @override
  String translatePlural(
    BuildContext context,
    String key,
    num count, {
    Map<String, String>? args,
  }) {
    final localization = FluentLocalization.of(context);
    if (localization == null) {
      _logMissingContext();
      return key;
    }

    _activeLocalization = localization;
    return localization.getPlural(key, count, args: args);
  }

  @override
  String translateWithoutContext(String key, {Map<String, String>? args}) {
    final localization = _activeLocalization;
    if (localization == null) {
      _logMissingContext();
      return key;
    }
    return localization.get(key, args: args);
  }

  @override
  String translatePluralWithoutContext(
    String key,
    num count, {
    Map<String, String>? args,
  }) {
    final localization = _activeLocalization;
    if (localization == null) {
      _logMissingContext();
      return key;
    }
    return localization.getPlural(key, count, args: args);
  }

  void _logMissingContext() {
    try {
      Fluent.get<LoggerApi>().logWarning(
        '⚠️ LocalizationApi: FluentLocalization not found in context '
        'or not yet loaded.',
      );
    } on Object {
      // Silently ignore if LoggerApi is not registered
    }
  }
}
