import 'package:fluent_localization_api/fluent_localization_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestLocalizationApi extends LocalizationApi {
  new({Locale? initialLocale})
    : _localeNotifier = ValueNotifier<Locale?>(initialLocale);

  final ValueNotifier<Locale?> _localeNotifier;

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
  String translateWithoutContext(String key, {Map<String, String>? args}) =>
      args == null ? key : '$key:$args';

  @override
  String translatePluralWithoutContext(
    String key,
    num count, {
    Map<String, String>? args,
  }) => '$key($count)';
}

void main() {
  group('LocalizationApi contract', () {
    test('supports dynamic locale updates and context-free translation', () {
      final api = _TestLocalizationApi(initialLocale: const Locale('en'));
      final emitted = <Locale?>[];
      api.localeListenable.addListener(() {
        emitted.add(api.localeListenable.value);
      });

      expect(api.currentLocale, const Locale('en'));
      api.setLocale(const Locale('es'));
      expect(api.currentLocale, const Locale('es'));
      expect(emitted, [const Locale('es')]);

      expect(api.translateWithoutContext('hello'), 'hello');
      expect(api.translatePluralWithoutContext('items', 3), 'items(3)');
      expect(
        api.getDelegates(
          const [Locale('en'), Locale('es')],
          defaultLocale: const Locale('en'),
          fallbackLocale: const Locale('en'),
          path: 'assets/languages',
          additionalPaths: const ['packages/auth/assets/languages'],
        ),
        isEmpty,
      );
    });
  });
}
