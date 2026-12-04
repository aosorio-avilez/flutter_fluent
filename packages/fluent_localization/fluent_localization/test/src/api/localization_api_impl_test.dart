import 'package:fluent_localization/fluent_localization.dart';
import 'package:fluent_localization/src/fluent_localization.dart';
import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/fake_assets_bundle.dart';

class MockLoggerApi extends Mock implements LoggerApi;

void main() {
  setUpAll(() {
    FluentLocalization.parser = (content) async => parseJson(content);
  });

  late MockLoggerApi mockLoggerApi;

  setUp(() async {
    mockLoggerApi = MockLoggerApi();
    await Fluent.build([const LocalizationModule()]);
    Fluent.mock<LoggerApi>(mockLoggerApi);
    addTearDown(Fluent.reset);
  });

  testWidgets('verify translate works via Context Extension', (tester) async {
    // Configuración simulada
    final locales = [const Locale('en')];
    final baseDelegates = Fluent.get<LocalizationApi>().getDelegates(
      locales,
      path: 'test/assets/languages',
    );
    final delegates = [
      FluentLocalizationDelegate(
        supportedLocales: locales,
        path: 'test/assets/languages',
        assetBundle: FakeAssetBundle(const {
          'test/assets/languages/en.json':
              '{"test": {"hello": "Hello {name}!"}}',
        }),
      ),
      ...baseDelegates.skip(1),
    ];

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: locales,
        localizationsDelegates: delegates,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              final testContent = context.tr(
                'test.hello',
                args: {'name': 'Developer'},
              );
              return Text(testContent);
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Hello Developer!'), findsOneWidget);
  });

  test('verify getDelegates returns correct configuration', () async {
    final api = Fluent.get<LocalizationApi>();

    final delegates = api.getDelegates([
      const Locale('es'),
      const Locale('en'),
    ]);

    expect(delegates.first, isA<FluentLocalizationDelegate>());
    // Verificamos que incluya los delegados nativos de Flutter también
    expect(delegates.length, greaterThan(1));
  });

  test('verify path configuration passed to delegate', () async {
    final api = Fluent.get<LocalizationApi>();
    const customPath = 'custom/assets/languages';

    final delegates = api.getDelegates([const Locale('es')], path: customPath);

    final delegate = delegates.first as FluentLocalizationDelegate;
    expect(delegate.path, customPath);
  });

  testWidgets('verify logWarning is called when localization is missing', (
    tester,
  ) async {
    final api = Fluent.get<LocalizationApi>();
    const key = 'test.hello';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Text(api.translate(context, key));
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    verify(
      () => mockLoggerApi.logWarning(
        any<String>(that: contains('FluentLocalization not found in context')),
      ),
    ).called(1);
    expect(find.text(key), findsOneWidget);
  });

  testWidgets(
    'verify dynamic setLocale, trPlural, and translateWithoutContext',
    (tester) async {
      final api = Fluent.get<LocalizationApi>();
      final locales = [const Locale('en'), const Locale('es')];
      final bundle = FakeAssetBundle(const {
        'test/assets/languages/en.json': '''
        {
          "greeting": "Hello",
          "items": {"zero": "None", "one": "1 item", "other": "{count} items"}
        }
        ''',
        'test/assets/languages/es.json': '''
        {
          "greeting": "Hola",
          "items": {"one": "1 elemento", "other": "{count} elementos"}
        }
        ''',
      });

      api.setLocale(const Locale('en'));
      expect(api.currentLocale, const Locale('en'));

      await tester.pumpWidget(
        ValueListenableBuilder<Locale?>(
          valueListenable: api.localeListenable,
          builder: (context, activeLocale, _) {
            final baseDelegates = api.getDelegates(
              locales,
              defaultLocale: activeLocale,
              fallbackLocale: const Locale('en'),
              path: 'test/assets/languages',
            );
            final first = baseDelegates.first as FluentLocalizationDelegate;
            final delegates = [
              FluentLocalizationDelegate(
                supportedLocales: first.supportedLocales,
                locale: first.locale,
                fallbackLocale: first.fallbackLocale,
                path: first.path,
                additionalPaths: first.additionalPaths,
                onLoaded: first.onLoaded,
                assetBundle: bundle,
              ),
              ...baseDelegates.skip(1),
            ];
            return MaterialApp(
              locale: activeLocale,
              supportedLocales: locales,
              localizationsDelegates: delegates,
              home: Scaffold(
                body: Builder(
                  builder: (context) => Column(
                    children: [
                      Text(context.tr('greeting')),
                      Text(context.trPlural('items', 3)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('3 items'), findsOneWidget);
      expect(api.translateWithoutContext('greeting'), 'Hello');
      expect(api.translatePluralWithoutContext('items', 0), 'None');

      api.setLocale(const Locale('es'));
      await tester.pumpAndSettle();
      expect(find.text('Hola'), findsOneWidget);
      expect(find.text('3 elementos'), findsOneWidget);
      expect(api.translateWithoutContext('greeting'), 'Hola');
    },
  );
}
