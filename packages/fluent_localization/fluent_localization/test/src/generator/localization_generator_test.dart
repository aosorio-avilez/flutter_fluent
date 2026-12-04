import 'dart:io';

import 'package:fluent_localization/src/generator/localization_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalizationGenerator', () {
    late Directory tempDir;
    late String inputPath;
    late String outputPath;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('fluent_loc_test');
      inputPath = '${tempDir.path}/assets/languages';
      outputPath = '${tempDir.path}/lib/generated_keys.g.dart';

      await Directory(inputPath).create(recursive: true);
    });

    tearDown(() async {
      await tempDir.delete(recursive: true);
    });

    test('should generate correct code from flat JSON', () async {
      final file = File('$inputPath/en.json');
      await file.writeAsString('{"title": "My App", "login": "Login"}');

      final generator = LocalizationGenerator(
        inputPath: inputPath,
        outputPath: outputPath,
      );

      await generator.generate();

      final outputFile = File(outputPath);
      expect(outputFile.existsSync(), isTrue);

      final content = await outputFile.readAsString();
      expect(content, contains("String get title => _context.tr('title');"));
      expect(content, contains("String get login => _context.tr('login');"));
    });

    test('should generate correct code from nested JSON', () async {
      final file = File('$inputPath/en.json');
      await file.writeAsString('''
      {
        "home": {
          "title": "Welcome",
          "subtitle": "Subtitle"
        }
      }
      ''');

      final generator = LocalizationGenerator(
        inputPath: inputPath,
        outputPath: outputPath,
      );

      await generator.generate();

      final content = await File(outputPath).readAsString();
      expect(
        content,
        contains("String get homeTitle => _context.tr('home.title');"),
      );
      expect(
        content,
        contains("String get homeSubtitle => _context.tr('home.subtitle');"),
      );
    });

    test('should generate methods for keys with arguments', () async {
      final file = File('$inputPath/en.json');
      await file.writeAsString('''
      {
        "greet": "Hello {name}!",
        "points": "You have {count} points in {category}"
      }
      ''');

      final generator = LocalizationGenerator(
        inputPath: inputPath,
        outputPath: outputPath,
      );

      await generator.generate();

      final content = await File(outputPath).readAsString();

      // Check greet method
      expect(content, contains('String greet({required String name})'));
      expect(
        content,
        contains("return _context.tr('greet', args: {'name': name});"),
      );

      // Check points method
      expect(
        content,
        contains(
          'String points({required String count, required String category})',
        ),
      );
      expect(content, contains("'count': count"));
      expect(content, contains("'category': category"));
    });

    test('should throw if base locale file is missing', () async {
      final generator = LocalizationGenerator(
        inputPath: inputPath,
        outputPath: outputPath,
        baseLocale: 'fr',
      );

      expect(generator.generate(), throwsException);
    });

    test(
      'should generate correct code from a different base locale (es.json)',
      () async {
        final file = File('$inputPath/es.json');
        await file.writeAsString('{"hola": "Hola Mundo"}');

        final generator = LocalizationGenerator(
          inputPath: inputPath,
          outputPath: outputPath,
          baseLocale: 'es',
        );

        await generator.generate();

        final content = await File(outputPath).readAsString();
        expect(content, contains("String get hola => _context.tr('hola');"));
      },
    );

    test('should escape quotes, dollar signs, and newlines safely', () async {
      final file = File('$inputPath/en.json');
      await file.writeAsString(r'''
      {
        "price's": "Cost is $10\nNext line",
        "continue": "Continue"
      }
      ''');

      final generator = LocalizationGenerator(
        inputPath: inputPath,
        outputPath: outputPath,
      );

      await generator.generate();

      final content = await File(outputPath).readAsString();
      expect(
        content,
        contains(r"String get prices => _context.tr('price\'s');"),
      );
      expect(content, contains(r'/// Value: "Cost is $10 Next line"'));
      expect(
        content,
        contains("String get continueKey => _context.tr('continue');"),
      );
    });

    test('should generate plural methods for plural JSON maps', () async {
      final file = File('$inputPath/en.json');
      await file.writeAsString('''
      {
        "items": {
          "zero": "No items",
          "one": "1 item",
          "other": "{count} items for {user}"
        }
      }
      ''');

      final generator = LocalizationGenerator(
        inputPath: inputPath,
        outputPath: outputPath,
      );

      await generator.generate();

      final content = await File(outputPath).readAsString();
      expect(
        content,
        contains('String items({required num count, required String user})'),
      );
      expect(
        content,
        contains(
          "return _context.trPlural('items', count, args: {'user': user});",
        ),
      );
    });

    test(
      'validateAll passes when complete and throws on missing keys',
      () async {
        await File('$inputPath/en.json').writeAsString('{"a": "A", "b": "B"}');
        await File('$inputPath/es.json').writeAsString('{"a": "A_es"}');

        final failingGenerator = LocalizationGenerator(
          inputPath: inputPath,
          outputPath: outputPath,
          validateAll: true,
        );

        await expectLater(failingGenerator.generate(), throwsException);

        await File('$inputPath/es.json')
            .writeAsString('{"a": "A_es", "b": "B_es"}');
        await failingGenerator.generate();
        expect(File(outputPath).existsSync(), isTrue);
      },
    );
  });
}
