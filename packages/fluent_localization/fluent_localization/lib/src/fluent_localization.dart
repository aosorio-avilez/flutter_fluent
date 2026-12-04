import 'dart:convert';
import 'dart:isolate';

import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

/// A function type that parses JSON content.
typedef JsonParser = Future<Map<String, String>> Function(String content);

/// The default path where JSON localization files are expected to be found.
///
/// This path is used if no custom path is provided during
/// [FluentLocalization] initialization.
/// The JSON files within this directory should be named after their
/// locale codes (e.g., `en.json`, `es.json`).
const defaultPath = 'assets/languages';

/// The threshold size (in characters) below which JSON parsing is done
/// synchronously on the main thread to avoid Isolate overhead.
const _kJsonIsolateThreshold = 50000;

/// A class that provides internationalization and localization
/// capabilities for Flutter applications.
///
/// It loads translation strings from JSON files located in [path] (and
/// optional [additionalPaths]) and provides methods to retrieve localized
/// strings and plurals based on [locale] with optional [fallbackLocale]
/// dictionary fallback.
class FluentLocalization {
  /// Creates an instance of [FluentLocalization].
  ///
  /// - [locale]: The primary language to load. Defaults to `en`.
  /// - [fallbackLocale]: Optional dictionary fallback locale used when a key
  ///   is missing in [locale].
  /// - [path]: Primary directory where language JSON files are stored.
  ///   Defaults to [defaultPath].
  /// - [additionalPaths]: Extra asset directories merged in order after [path].
  /// - [bundle]: Asset bundle used to load asset strings. Defaults to
  ///   `rootBundle`.
  new({
    this.locale = const Locale('en'),
    this.fallbackLocale,
    this.path = defaultPath,
    this.additionalPaths = const [],
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  /// Gets the current [JsonParser].
  static JsonParser? get parser => _parserOverride;

  /// Sets a custom [JsonParser] to be used for parsing localization files.
  ///
  /// This is primarily intended for use in unit tests to provide a
  /// synchronous parser and avoid isolate-related issues.
  @visibleForTesting
  static set parser(JsonParser? parser) => _parserOverride = parser;

  static JsonParser? _parserOverride;

  /// The locale for which the localization strings are loaded.
  final Locale locale;

  /// Optional fallback locale consulted per missing key.
  final Locale? fallbackLocale;

  /// The primary directory where language JSON files are stored.
  final String path;

  /// Additional asset directories merged in order after [path].
  final List<String> additionalPaths;

  /// The asset bundle used to load the localization files.
  final AssetBundle _bundle;

  /// A map containing the loaded localization strings for [locale].
  final Map<String, String> _strings = {};

  /// A map containing the loaded fallback strings for [fallbackLocale].
  final Map<String, String> _fallbackStrings = {};

  /// Retrieves the [FluentLocalization] instance from the nearest
  /// [BuildContext].
  ///
  /// Returns `null` if no [FluentLocalization] is found in the widget tree.
  static FluentLocalization? of(BuildContext context) =>
      Localizations.of<FluentLocalization>(context, FluentLocalization);

  /// Loads the localization strings for [locale] (and [fallbackLocale], if
  /// configured) from [path] and [additionalPaths].
  Future<void> load() async {
    final paths = <String>[path, ...additionalPaths];

    final fb = fallbackLocale;
    if (fb != null && fb != locale) {
      await _loadLocaleAcrossPaths(fb, paths, _fallbackStrings);
    }

    await _loadLocaleAcrossPaths(locale, paths, _strings);
  }

  Future<void> _loadLocaleAcrossPaths(
    Locale targetLocale,
    List<String> paths,
    Map<String, String> targetMap,
  ) async {
    for (final basePath in paths) {
      final filePath = '$basePath/$targetLocale.json';
      try {
        final content = await _loadLocaleString(basePath, targetLocale);
        if (content.isEmpty) continue;

        final Map<String, String> strings;
        if (_parserOverride != null) {
          strings = await _parserOverride!(content);
        } else if (kIsWeb || content.length < _kJsonIsolateThreshold) {
          strings = parseJson(content);
        } else {
          strings = await Isolate.run(() => parseJson(content));
        }

        targetMap.addAll(strings);
      } on Object catch (e, stack) {
        if (kDebugMode) {
          try {
            Fluent.get<LoggerApi>().logError(
              '❌ FluentLocalization: Failed to load $filePath\n'
              'Error: $e',
              stackTrace: stack,
            );
          } on Object {
            // Silently ignore if LoggerApi is not registered
          }
        }
      }
    }
  }

  Future<String> _loadLocaleString(String basePath, Locale targetLocale) async {
    final filePath = '$basePath/$targetLocale.json';
    try {
      return await _bundle.loadString(filePath);
    } on Object {
      final countryCode = targetLocale.countryCode;
      if (countryCode != null && countryCode.isNotEmpty) {
        final fallbackPath = '$basePath/${targetLocale.languageCode}.json';
        return await _bundle.loadString(fallbackPath);
      }
      rethrow;
    }
  }

  /// Retrieves a localized string for the given [key].
  ///
  /// Checks [locale] first, then [fallbackLocale] if configured. If [args] are
  /// provided, `{placeholder}` tokens are replaced with the map values.
  @pragma('vm:prefer-inline')
  String get(String key, {Map<String, String>? args}) {
    final value = _strings[key] ?? _fallbackStrings[key];

    if (value == null) {
      _logMissingKey(key);
      return key;
    }

    if (args != null && args.isNotEmpty) {
      return _formatValue(value, args);
    }

    return value;
  }

  /// Retrieves a pluralized localized string for [key] and [count].
  ///
  /// Resolves `$key.zero`, `$key.one`, `$key.two`, or `$key.other` (falling
  /// back to `$key.other` when a specific form is absent), consulting
  /// [fallbackLocale] per key if missing in [locale]. Automatically supplies
  /// `{count}` unless overridden in [args].
  String getPlural(String key, num count, {Map<String, String>? args}) {
    final category = switch (count) {
      0 => 'zero',
      1 => 'one',
      2 => 'two',
      _ => 'other',
    };

    final candidateKey = '$key.$category';
    final otherKey = '$key.other';

    final value =
        _strings[candidateKey] ??
        _strings[otherKey] ??
        _fallbackStrings[candidateKey] ??
        _fallbackStrings[otherKey];

    if (value == null) {
      _logMissingKey(candidateKey);
      return key;
    }

    final mergedArgs = <String, String>{'count': '$count', ...?args};
    return _formatValue(value, mergedArgs);
  }

  void _logMissingKey(String key) {
    assert(() {
      try {
        Fluent.get<LoggerApi>().logWarning(
          '⚠️ FluentLocalization: Missing key "$key" for locale $locale',
        );
      } on Object {
        // Silently ignore if LoggerApi is not registered
      }
      return true;
    }(), 'Missing key "$key" for locale $locale');
  }

  static final _argRegExp = RegExp(r'\{([^\}]+)\}');

  String _formatValue(String value, Map<String, String> arguments) {
    return value.replaceAllMapped(_argRegExp, (match) {
      final key = match.group(1);
      return arguments[key] ?? match.group(0)!;
    });
  }
}

/// Parses the JSON content and flattens it into a map.
Map<String, String> parseJson(String content) {
  final dynamic jsonMap = json.decode(content);
  final result = <String, String>{};

  if (jsonMap is Map<String, dynamic>) {
    flattenStringsRecursive(jsonMap, result);
  }
  return result;
}

/// Recursively flattens a nested JSON map into a single-level map.
void flattenStringsRecursive(
  Map<String, dynamic> data,
  Map<String, String> result, [
  String prefix = '',
]) {
  for (final entry in data.entries) {
    final key = entry.key;
    final value = entry.value;
    final newKey = prefix.isEmpty ? key : '$prefix.$key';

    if (value is Map<String, dynamic>) {
      flattenStringsRecursive(value, result, newKey);
    } else if (value != null) {
      result[newKey] = value.toString();
    }
  }
}
