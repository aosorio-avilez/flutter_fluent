import 'package:fluent_environment_api/src/environment_type.dart';
import 'package:flutter/widgets.dart';

/// Abstract definition of an Application Environment.
///
/// Clients must extend this class to provide specific configuration values.
@immutable
abstract class Environment {
  /// Creates an [Environment].
  const new();

  /// The primary color associated with this environment (e.g., Red for Dev).
  Color get color;

  /// The display name of the environment.
  String get name;

  /// The classification of the environment.
  EnvironmentType get type;

  /// A map of configuration values (API Keys, Base URLs, etc.).
  Map<String, String> get values;

  /// A map of feature flags.
  Map<String, bool> get features => const <String, bool>{};

  /// A set of keys that should be redacted in logs or UI.
  Set<String> get sensitiveKeys => const <String>{};

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Environment && other.name == name && other.type == type;
  }

  @override
  int get hashCode => Object.hash(name, type);
}

/// Convenience extensions to avoid verbose [EnvironmentType] checks.
extension EnvironmentExt on Environment {
  /// Whether this environment is [EnvironmentType.prod].
  bool get isProduction => type == EnvironmentType.prod;

  /// Whether this environment is [EnvironmentType.stg].
  bool get isStaging => type == EnvironmentType.stg;

  /// Whether this environment is [EnvironmentType.uat].
  bool get isUat => type == EnvironmentType.uat;

  /// Whether this environment is [EnvironmentType.qa].
  bool get isQa => type == EnvironmentType.qa;

  /// Whether this environment is [EnvironmentType.dev].
  bool get isDevelopment => type == EnvironmentType.dev;
}

/// Type-safe readers for string-backed [Environment.values].
extension EnvironmentValuesExt on Environment {
  /// Returns the string value for [key], or [defaultValue] if missing.
  String? getString(String key, {String? defaultValue}) =>
      values[key] ?? defaultValue;

  /// Returns the string value for [key], throwing a [StateError] if missing.
  String requireValue(String key) {
    final value = values[key];
    if (value == null) {
      throw StateError('Missing required environment key "$key" in "$name".');
    }
    return value;
  }

  /// Parses [key] as an `int`, returning [defaultValue] if missing or invalid.
  int? getInt(String key, {int? defaultValue}) {
    final raw = values[key];
    if (raw == null) return defaultValue;
    return int.tryParse(raw.trim()) ?? defaultValue;
  }

  /// Parses [key] as a `double`, returning [defaultValue] if missing or
  /// invalid.
  double? getDouble(String key, {double? defaultValue}) {
    final raw = values[key];
    if (raw == null) return defaultValue;
    return double.tryParse(raw.trim()) ?? defaultValue;
  }

  /// Parses [key] as a `bool` (`'true'`/`'false'`, case-insensitive),
  /// returning [defaultValue] if missing or invalid.
  bool? getBool(String key, {bool? defaultValue}) {
    final raw = values[key]?.trim().toLowerCase();
    if (raw == 'true') return true;
    if (raw == 'false') return false;
    return defaultValue;
  }

  /// Parses [key] as a [Uri], returning [defaultValue] if missing or invalid.
  Uri? getUri(String key, {Uri? defaultValue}) {
    final raw = values[key]?.trim();
    if (raw == null || raw.isEmpty) return defaultValue;
    return Uri.tryParse(raw) ?? defaultValue;
  }
}
