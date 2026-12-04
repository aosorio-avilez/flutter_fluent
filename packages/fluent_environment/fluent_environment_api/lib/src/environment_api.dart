import 'package:fluent_environment_api/src/environment.dart';
import 'package:fluent_environment_api/src/environment_action.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Interface defining the public contract for Fluent environment management.
abstract class EnvironmentApi {
  /// Creates an [EnvironmentApi].
  const new();

  /// Returns the current registered [Environment].
  Environment get environment;

  /// The list of available environments for switching.
  List<Environment> get availableEnvironments;

  /// A notifier that emits whenever the environment or overrides change.
  ValueListenable<Environment> get environmentNotifier;

  /// Updates the current [environment], clears runtime overrides, and resets
  /// registered dependent services.
  void updateEnvironment(Environment environment);

  /// Registers a service type [T] to be reset whenever the environment or
  /// configuration overrides change.
  void registerResetService<T extends Object>();

  /// Shows the environment inspector bottom sheet.
  Future<void> showInspector(
    BuildContext context, {
    String? configValuesLabel,
    String? noValuesLabel,
    GlobalKey<NavigatorState>? navigatorKey,
  });

  /// Checks if a feature flag [key] is enabled (applying runtime overrides).
  bool isFeatureEnabled(String key);

  /// Sets a feature flag [value] override at runtime.
  void setFeatureFlag(String key, {required bool value});

  /// Unmodifiable view of active runtime feature flag overrides.
  Map<String, bool> get featureOverrides;

  /// Returns the effective configuration value for [key] (checking runtime
  /// overrides first, then [Environment.values], then [defaultValue]).
  String? getValue(String key, {String? defaultValue});

  /// Combined map of [Environment.values] with active runtime overrides.
  Map<String, String> get effectiveValues;

  /// Unmodifiable view of active runtime configuration value overrides.
  Map<String, String> get valueOverrides;

  /// Sets a runtime configuration [value] override for [key].
  void setValueOverride(String key, String value);

  /// Removes a runtime configuration override for [key].
  void removeValueOverride(String key);

  /// Clears all runtime feature and configuration overrides.
  void clearOverrides();

  /// Registers a custom [action] to be displayed in the environment inspector.
  void registerAction(EnvironmentAction action);

  /// The list of registered custom actions.
  List<EnvironmentAction> get registeredActions;
}

/// Type-safe readers on [EnvironmentApi] that respect runtime overrides.
extension EnvironmentApiTypedExt on EnvironmentApi {
  /// Returns the required configuration value for [key], throwing a
  /// [StateError] if missing.
  String requireValue(String key) {
    final value = getValue(key);
    if (value == null) {
      throw StateError(
        'Missing required environment key "$key" in "${environment.name}".',
      );
    }
    return value;
  }

  /// Parses the effective value for [key] as an `int`.
  int? getInt(String key, {int? defaultValue}) {
    final raw = getValue(key);
    if (raw == null) return defaultValue;
    return int.tryParse(raw.trim()) ?? defaultValue;
  }

  /// Parses the effective value for [key] as a `double`.
  double? getDouble(String key, {double? defaultValue}) {
    final raw = getValue(key);
    if (raw == null) return defaultValue;
    return double.tryParse(raw.trim()) ?? defaultValue;
  }

  /// Parses the effective value for [key] as a `bool`.
  bool? getBool(String key, {bool? defaultValue}) {
    final raw = getValue(key)?.trim().toLowerCase();
    if (raw == 'true') return true;
    if (raw == 'false') return false;
    return defaultValue;
  }

  /// Parses the effective value for [key] as a [Uri].
  Uri? getUri(String key, {Uri? defaultValue}) {
    final raw = getValue(key)?.trim();
    if (raw == null || raw.isEmpty) return defaultValue;
    return Uri.tryParse(raw) ?? defaultValue;
  }
}
