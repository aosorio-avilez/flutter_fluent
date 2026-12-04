import 'dart:io';

import 'package:fluent_localization/src/generator/localization_generator.dart';

/// CLI entrypoint for generating type-safe localization keys.
///
/// Supports positional arguments (`[inputPath] [outputPath] [baseLocale]`)
/// as well as `--input=<path>`, `--output=<path>`, `--base-locale=<locale>`,
/// and `--validate-all`.
Future<void> main(List<String> args) async {
  stdout.writeln('🚀 Fluent Localization: Starting code generation...');

  var inputPath = 'assets/languages';
  var outputPath = 'lib/localization_keys.g.dart';
  var baseLocale = 'en';
  var validateAll = false;

  final positional = <String>[];
  for (final arg in args) {
    if (arg == '--validate-all') {
      validateAll = true;
    } else if (arg.startsWith('--input=')) {
      inputPath = arg.substring('--input='.length);
    } else if (arg.startsWith('--output=')) {
      outputPath = arg.substring('--output='.length);
    } else if (arg.startsWith('--base-locale=')) {
      baseLocale = arg.substring('--base-locale='.length);
    } else {
      positional.add(arg);
    }
  }

  if (positional.isNotEmpty) inputPath = positional[0];
  if (positional.length > 1) outputPath = positional[1];
  if (positional.length > 2) baseLocale = positional[2];

  final generator = LocalizationGenerator(
    inputPath: inputPath,
    outputPath: outputPath,
    baseLocale: baseLocale,
    validateAll: validateAll,
  );

  try {
    await generator.generate();
    stdout
      ..writeln('✅ Fluent Localization: Code generation completed!')
      ..writeln('📍 Generated file: $outputPath');
  } on Object catch (e) {
    stderr
      ..writeln('❌ Fluent Localization: Generation failed')
      ..writeln('Error: $e');
    exitCode = 1;
  }
}
