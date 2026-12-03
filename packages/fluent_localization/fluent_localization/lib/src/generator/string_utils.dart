/// Utilities for string manipulation in the generator.
class StringUtils {
  static const _dartReservedKeywords = {
    'abstract',
    'as',
    'assert',
    'async',
    'await',
    'base',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'covariant',
    'default',
    'deferred',
    'do',
    'dynamic',
    'else',
    'enum',
    'export',
    'extends',
    'extension',
    'external',
    'factory',
    'false',
    'final',
    'finally',
    'for',
    'function',
    'get',
    'hide',
    'if',
    'implements',
    'import',
    'in',
    'interface',
    'is',
    'late',
    'library',
    'mixin',
    'new',
    'null',
    'of',
    'on',
    'operator',
    'part',
    'required',
    'rethrow',
    'return',
    'sealed',
    'set',
    'show',
    'static',
    'super',
    'switch',
    'sync',
    'this',
    'throw',
    'true',
    'try',
    'type',
    'typedef',
    'var',
    'void',
    'when',
    'while',
    'with',
    'yield',
  };

  static final _separatorRegExp = RegExp(r'[._\-\s]+([a-zA-Z0-9])');
  static final _trailingSeparatorsRegExp = RegExp(r'[^a-zA-Z0-9_$]');
  static final _startsWithDigitRegExp = RegExp('^[0-9]');

  /// Converts a snake_case, kebab-case, or dot.notation string to a valid
  /// Dart camelCase identifier.
  static String toCamelCase(String text) {
    if (text.isEmpty) return 'key';

    final camelCase = text
        .replaceAllMapped(_separatorRegExp, (match) {
          return match.group(1)!.toUpperCase();
        })
        .replaceAll(_trailingSeparatorsRegExp, '');

    if (camelCase.isEmpty) return 'key';

    var identifier = camelCase[0].toLowerCase() + camelCase.substring(1);

    if (_startsWithDigitRegExp.hasMatch(identifier)) {
      identifier = 'key$identifier';
    }

    if (_dartReservedKeywords.contains(identifier)) {
      identifier = '${identifier}Key';
    }

    return identifier;
  }
}
