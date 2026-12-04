import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Provides the public contract for Fluent localization operations.
///
/// Defines delegate configuration, context-aware and context-free string and
/// plural translation, and reactive locale management.
abstract class LocalizationApi {
  /// Creates a [LocalizationApi].
  const new();

  /// The currently active [Locale], or `null` if not yet initialized.
  Locale? get currentLocale;

  /// A [ValueListenable] that emits whenever the active locale changes.
  ValueListenable<Locale?> get localeListenable;

  /// Updates the active [locale] and notifies [localeListenable] listeners.
  void setLocale(Locale locale);

  /// Returns a list of localization delegates for the specified [locales].
  ///
  /// - [defaultLocale]: Optional initial/forced locale.
  /// - [fallbackLocale]: Optional dictionary fallback locale used when a key
  ///   is missing in the active locale.
  /// - [path]: Primary directory containing locale JSON files.
  /// - [additionalPaths]: Extra JSON asset directories merged in order after
  ///   [path] (useful for modular packages).
  List<LocalizationsDelegate<dynamic>> getDelegates(
    List<Locale> locales, {
    Locale? defaultLocale,
    Locale? fallbackLocale,
    String? path,
    List<String>? additionalPaths,
  });

  /// Translates [key] using the active localization inherited from [context].
  ///
  /// Optional [args] substitute `{placeholder}` tokens in the resolved string.
  String translate(
    BuildContext context,
    String key, {
    Map<String, String>? args,
  });

  /// Translates a pluralized [key] for [count] using [context].
  ///
  /// Automatically provides `{count}` unless explicitly overridden in [args].
  String translatePlural(
    BuildContext context,
    String key,
    num count, {
    Map<String, String>? args,
  });

  /// Translates [key] without requiring a [BuildContext], using the most
  /// recently loaded localization dictionary.
  String translateWithoutContext(String key, {Map<String, String>? args});

  /// Translates a pluralized [key] for [count] without requiring a
  /// [BuildContext], using the most recently loaded localization dictionary.
  String translatePluralWithoutContext(
    String key,
    num count, {
    Map<String, String>? args,
  });
}
