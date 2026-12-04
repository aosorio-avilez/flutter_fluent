import 'package:fluent_localization_api/fluent_localization_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Minimal in-memory implementation demonstrating the [LocalizationApi] 2.0
/// contract.
class InMemoryLocalizationApi extends LocalizationApi {
  /// Creates an [InMemoryLocalizationApi].
  new({Locale initialLocale = const Locale('en')})
    : _localeNotifier = ValueNotifier<Locale?>(initialLocale);

  final ValueNotifier<Locale?> _localeNotifier;

  static const _translations = <String, Map<String, String>>{
    'en': {
      'greeting': 'Hello {name}!',
      'items.zero': 'No items',
      'items.one': '1 item',
      'items.other': '{count} items',
    },
    'es': {
      'greeting': '¡Hola {name}!',
      'items.zero': 'Sin elementos',
      'items.one': '1 elemento',
      'items.other': '{count} elementos',
    },
  };

  @override
  Locale? get currentLocale => _localeNotifier.value;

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
  }) => const [];

  @override
  String translate(
    BuildContext context,
    String key, {
    Map<String, String>? args,
  }) => translateWithoutContext(key, args: args);

  @override
  String translatePlural(
    BuildContext context,
    String key,
    num count, {
    Map<String, String>? args,
  }) => translatePluralWithoutContext(key, count, args: args);

  @override
  String translateWithoutContext(String key, {Map<String, String>? args}) {
    final code = currentLocale?.languageCode ?? 'en';
    var value = _translations[code]?[key] ?? _translations['en']?[key] ?? key;
    args?.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return value;
  }

  @override
  String translatePluralWithoutContext(
    String key,
    num count, {
    Map<String, String>? args,
  }) {
    final suffix = switch (count) {
      0 => 'zero',
      1 => 'one',
      _ => 'other',
    };
    return translateWithoutContext(
      '$key.$suffix',
      args: {'count': '$count', ...?args},
    );
  }
}

void main() {
  final api = InMemoryLocalizationApi();
  // Prints: Hello Fluent!
  // ignore: avoid_print
  print(api.translateWithoutContext('greeting', args: {'name': 'Fluent'}));

  api.setLocale(const Locale('es'));
  // Prints: 3 elementos
  // ignore: avoid_print
  print(api.translatePluralWithoutContext('items', 3));
}
