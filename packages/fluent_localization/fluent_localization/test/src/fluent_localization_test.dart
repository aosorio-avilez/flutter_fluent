import 'package:fluent_localization/src/fluent_localization.dart';
import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLoggerApi extends Mock implements LoggerApi;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    FluentLocalization.parser = (content) async => parseJson(content);
  });

  late MockLoggerApi mockLoggerApi;

  setUp(() {
    mockLoggerApi = MockLoggerApi();
    Fluent.mock<LoggerApi>(mockLoggerApi);
    addTearDown(Fluent.reset);
  });
  // Definimos los "archivos" que existen en nuestra memoria para la prueba
  final fakeAssets = {
    'assets/languages/en.json': '''
      {
        "title": "Title", 
        "test": {
          "hello": "Hello {name}!",
          "nested": "Nested Value"
        }
      }
    ''',
    'assets/languages/es.json': '{"title": "Titulo"}',
  };

  group('FluentLocalization Unit Tests', () {
    test('verify load resolves strings correctly using FakeBundle', () async {
      final localization = FluentLocalization(
        bundle: FakeAssetBundle(fakeAssets),
      );

      await localization.load();

      expect(localization.get('title'), 'Title');
      expect(localization.get('test.nested'), 'Nested Value');
    });

    test('verify get returns formatted string with arguments', () async {
      final localization = FluentLocalization(
        bundle: FakeAssetBundle(fakeAssets),
      );

      await localization.load();

      expect(
        localization.get('test.hello', args: {'name': 'Dev'}),
        'Hello Dev!',
      );
    });

    test('verify get ignores unused arguments', () async {
      final localization = FluentLocalization(
        bundle: FakeAssetBundle(fakeAssets),
      );

      await localization.load();

      expect(
        localization.get(
          'test.hello',
          args: {'name': 'Dev', 'unused': 'Value'},
        ),
        'Hello Dev!',
      );
    });

    test('verify get preserves placeholders for missing arguments', () async {
      final localization = FluentLocalization(
        bundle: FakeAssetBundle(fakeAssets),
      );

      await localization.load();

      expect(
        localization.get('test.hello', args: {'wrong': 'Dev'}),
        'Hello {name}!',
      );
    });

    test(
      'verify load handles missing file gracefully (Safe Fallback)',
      () async {
        final localization = FluentLocalization(
          path: 'wrong/path',
          bundle: FakeAssetBundle(fakeAssets),
        );

        await localization.load();

        expect(localization.get('title'), 'title');
      },
    );

    test('verify get returns key when translation is missing', () async {
      final localization = FluentLocalization(
        bundle: FakeAssetBundle(fakeAssets),
      );

      await localization.load();

      expect(localization.get('missing.key'), 'missing.key');

      verify(
        () => mockLoggerApi.logWarning(
          any<String>(that: contains('Missing key "missing.key"')),
        ),
      ).called(1);
    });

    test('verify load logs error on missing file', () async {
      final localization = FluentLocalization(
        path: 'wrong/path',
        bundle: FakeAssetBundle(fakeAssets),
      );

      await localization.load();

      verify(
        () => mockLoggerApi.logError(
          any<String>(that: contains('Failed to load')),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test(
      'verify load falls back to languageCode when countryCode file is missing',
      () async {
        final localization = FluentLocalization(
          locale: const Locale('es', 'MX'),
          bundle: FakeAssetBundle(fakeAssets),
        );

        await localization.load();

        expect(localization.get('title'), 'Titulo');
      },
    );

    test('verify fallbackLocale resolves missing keys per key', () async {
      final localization = FluentLocalization(
        locale: const Locale('es'),
        fallbackLocale: const Locale('en'),
        bundle: FakeAssetBundle(fakeAssets),
      );

      await localization.load();

      expect(localization.get('title'), 'Titulo');
      expect(localization.get('test.nested'), 'Nested Value');
    });

    test(
      'verify additionalPaths merges modular dictionaries in order',
      () async {
        final localization = FluentLocalization(
          additionalPaths: const ['packages/auth/assets/languages'],
          bundle: FakeAssetBundle({
            ...fakeAssets,
            'packages/auth/assets/languages/en.json':
                '{"auth": {"login": "Sign in"}, "title": "Auth Title"}',
          }),
        );

        await localization.load();

        expect(localization.get('test.nested'), 'Nested Value');
        expect(localization.get('auth.login'), 'Sign in');
        expect(localization.get('title'), 'Auth Title');
      },
    );

    test(
      'verify getPlural resolves zero, one, two, other, and fallback',
      () async {
        final localization = FluentLocalization(
          locale: const Locale('es'),
          fallbackLocale: const Locale('en'),
          bundle: FakeAssetBundle(const {
            'assets/languages/en.json': '''
          {
            "items": {
              "zero": "No items",
              "one": "One item",
              "two": "Two items",
              "other": "{count} items"
            },
            "alerts": {
              "one": "1 alert",
              "other": "{count} alerts"
            }
          }
          ''',
            'assets/languages/es.json': '''
          {
            "items": {
              "one": "Un elemento",
              "other": "{count} elementos"
            }
          }
          ''',
          }),
        );

        await localization.load();

        expect(localization.getPlural('items', 1), 'Un elemento');
        expect(localization.getPlural('items', 5), '5 elementos');
        expect(localization.getPlural('items', 0), '0 elementos');
        expect(localization.getPlural('alerts', 1), '1 alert');
        expect(localization.getPlural('alerts', 3), '3 alerts');
        expect(localization.getPlural('missing.plural', 2), 'missing.plural');
      },
    );
  });
}

// --- UTILITY CLASS ---

/// Un AssetBundle falso que sirve datos desde un Map en memoria.
/// Esto elimina la necesidad de usar 'testWidgets' o 'BinaryMessenger'.
class FakeAssetBundle extends AssetBundle {
  new(this.data);
  final Map<String, String> data;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (data.containsKey(key)) {
      return data[key]!;
    }
    // Simulamos el error nativo de Flutter cuando no encuentra un asset
    throw FlutterError('Unable to load asset: "$key"');
  }

  @override
  Future<ByteData> load(String key) async {
    throw UnimplementedError('Text-only bundle for testing');
  }
}
