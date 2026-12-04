import 'dart:convert';
import 'dart:io';

import 'package:fluent_localization/src/generator/string_utils.dart';

/// Generates type-safe Dart localization key extensions from JSON files.
class LocalizationGenerator {
  /// Creates a [LocalizationGenerator].
  const new({
    this.inputPath = 'assets/languages',
    this.outputPath = 'lib/localization_keys.g.dart',
    this.baseLocale = 'en',
    this.validateAll = false,
  });

  /// Directory containing locale JSON files.
  final String inputPath;

  /// Output path for the generated Dart file.
  final String outputPath;

  /// Base locale filename (without `.json`) used as the source of truth.
  final String baseLocale;

  /// When `true`, validates that every other `*.json` file in [inputPath]
  /// contains all keys defined in [baseLocale].
  final bool validateAll;

  static final _argRegExp = RegExp(r'\{([^\}]+)\}');
  static const _pluralCategories = {
    'zero',
    'one',
    'two',
    'few',
    'many',
    'other',
  };

  /// Runs code generation and optional cross-locale key validation.
  Future<void> generate() async {
    final directory = Directory(inputPath);
    // ignore: avoid_slow_async_io, Required for CLI tool to check directory existence.
    if (!await directory.exists()) {
      throw Exception('Directory not found: $inputPath');
    }

    final baseFile = File('$inputPath/$baseLocale.json');
    // ignore: avoid_slow_async_io, Required for CLI tool to read the base translation file.
    if (!await baseFile.exists()) {
      throw Exception(
        'Base localization file not found: $inputPath/$baseLocale.json',
      );
    }

    final content = await baseFile.readAsString();
    final dynamic jsonMap = json.decode(content);

    if (jsonMap is! Map<String, dynamic>) {
      throw Exception('Invalid JSON format in $baseLocale.json');
    }

    if (validateAll) {
      await _validateAllLocales(directory, jsonMap);
    }

    final entries = <String, _GeneratedEntry>{};
    _collectEntries(jsonMap, entries);

    final buffer = StringBuffer();
    _writeHeader(buffer);
    _writeExtension(buffer);
    _writeHelperClass(buffer, entries);

    final outputFile = File(outputPath);
    final parent = outputFile.parent;
    // ignore: avoid_slow_async_io, Required for CLI tool to ensure output directory exists.
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    await outputFile.writeAsString(buffer.toString());
  }

  Future<void> _validateAllLocales(
    Directory directory,
    Map<String, dynamic> baseJson,
  ) async {
    final baseKeys = <String, String>{};
    _flattenAllStrings(baseJson, baseKeys);

    final errors = <String>[];
    await for (final entity in directory.list()) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      final fileName = entity.uri.pathSegments.last;
      if (fileName == '$baseLocale.json') continue;

      final dynamic decoded = json.decode(await entity.readAsString());
      if (decoded is! Map<String, dynamic>) {
        errors.add('$fileName: invalid JSON root object');
        continue;
      }

      final localeKeys = <String, String>{};
      _flattenAllStrings(decoded, localeKeys);

      final missing = baseKeys.keys
          .where((k) => !localeKeys.containsKey(k))
          .toList();
      if (missing.isNotEmpty) {
        errors.add('$fileName missing keys: ${missing.join(', ')}');
      }
    }

    if (errors.isNotEmpty) {
      throw Exception('Localization validation failed:\n${errors.join('\n')}');
    }
  }

  void _flattenAllStrings(
    Map<String, dynamic> data,
    Map<String, String> result, [
    String prefix = '',
  ]) {
    data.forEach((key, value) {
      final newKey = prefix.isEmpty ? key : '$prefix.$key';
      if (value is Map<String, dynamic>) {
        _flattenAllStrings(value, result, newKey);
      } else if (value != null) {
        result[newKey] = value.toString();
      }
    });
  }

  bool _isPluralMap(Map<String, dynamic> map) {
    if (!map.containsKey('other') || map.isEmpty) return false;
    return map.entries.every(
      (e) => _pluralCategories.contains(e.key) && e.value is! Map,
    );
  }

  void _collectEntries(
    Map<String, dynamic> data,
    Map<String, _GeneratedEntry> result, [
    String prefix = '',
  ]) {
    data.forEach((key, value) {
      final newKey = prefix.isEmpty ? key : '$prefix.$key';
      if (value is Map<String, dynamic>) {
        if (_isPluralMap(value)) {
          final sample = value['other'].toString();
          final allArgs = <String>{
            for (final v in value.values) ..._extractArgs(v.toString()),
          }..remove('count');
          result[newKey] = _GeneratedEntry(
            sampleValue: sample,
            isPlural: true,
            args: allArgs.toList(),
          );
        } else {
          _collectEntries(value, result, newKey);
        }
      } else {
        final strValue = value.toString();
        result[newKey] = _GeneratedEntry(
          sampleValue: strValue,
          isPlural: false,
          args: _extractArgs(strValue),
        );
      }
    });
  }

  void _writeHeader(StringBuffer buffer) {
    buffer
      ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
      ..writeln(
        '// ignore_for_file: avoid_redundant_argument_values, lines_longer_than_80_chars, public_member_api_docs, unused_element, prefer_const_constructors, library_private_types_in_public_api, directives_ordering',
      )
      ..writeln()
      ..writeln(
        "import 'package:fluent_localization/fluent_localization.dart';",
      )
      ..writeln("import 'package:flutter/widgets.dart';")
      ..writeln();
  }

  void _writeExtension(StringBuffer buffer) {
    buffer
      ..writeln('extension LocalizationKeysExtension on BuildContext {')
      ..writeln('  /// Helper to access localization keys in a type-safe way.')
      ..writeln('  _LocalizationKeys get loc => _LocalizationKeys(this);')
      ..writeln('}')
      ..writeln();
  }

  void _writeHelperClass(
    StringBuffer buffer,
    Map<String, _GeneratedEntry> entries,
  ) {
    buffer
      ..writeln('class _LocalizationKeys {')
      ..writeln('  const _LocalizationKeys(this._context);')
      ..writeln()
      ..writeln('  final BuildContext _context;')
      ..writeln();

    entries.forEach((key, entry) {
      final camelCaseKey = StringUtils.toCamelCase(key);
      final escapedKey = _escapeDartString(key);
      final docKey = _escapeDocComment(key);
      final docValue = _escapeDocComment(entry.sampleValue);

      buffer
        ..writeln('  /// Translation for "$docKey"')
        ..writeln('  /// Value: "$docValue"');

      if (entry.isPlural) {
        final extraParams = entry.args
            .map((a) => ', required String $a')
            .join();
        if (entry.args.isEmpty) {
          buffer
            ..writeln('  String $camelCaseKey({required num count}) {')
            ..writeln("    return _context.trPlural('$escapedKey', count);")
            ..writeln('  }');
        } else {
          final mapEntries = entry.args
              .map((a) => "'${_escapeDartString(a)}': $a")
              .join(', ');
          buffer
            ..writeln(
              '  String $camelCaseKey({required num count$extraParams}) {',
            )
            ..writeln(
              "    return _context.trPlural('$escapedKey', count, "
              'args: {$mapEntries});',
            )
            ..writeln('  }');
        }
      } else if (entry.args.isEmpty) {
        buffer.writeln(
          "  String get $camelCaseKey => _context.tr('$escapedKey');",
        );
      } else {
        final params = entry.args.map((a) => 'required String $a').join(', ');
        final mapEntries = entry.args
            .map((a) => "'${_escapeDartString(a)}': $a")
            .join(', ');

        buffer
          ..writeln('  String $camelCaseKey({$params}) {')
          ..writeln(
            "    return _context.tr('$escapedKey', args: {$mapEntries});",
          )
          ..writeln('  }');
      }
      buffer.writeln();
    });

    buffer.writeln('}');
  }

  String _escapeDartString(String input) {
    return input
        .replaceAll(r'\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll(r'$', r'\$')
        .replaceAll('\r', r'\r')
        .replaceAll('\n', r'\n');
  }

  String _escapeDocComment(String input) {
    return input.replaceAll('\r', ' ').replaceAll('\n', ' ');
  }

  List<String> _extractArgs(String value) {
    final matches = _argRegExp.allMatches(value);
    return matches.map((m) => m.group(1)!).toSet().toList();
  }
}

class _GeneratedEntry {
  const new({
    required this.sampleValue,
    required this.isPlural,
    required this.args,
  });

  final String sampleValue;
  final bool isPlural;
  final List<String> args;
}
