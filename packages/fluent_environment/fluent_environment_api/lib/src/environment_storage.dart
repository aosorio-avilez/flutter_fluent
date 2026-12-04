import 'dart:async';

/// Optional persistence contract for remembering QA environment selections
/// and runtime overrides across application restarts.
abstract class EnvironmentStorage {
  /// Creates an [EnvironmentStorage].
  const new();

  /// Reads the persisted `Environment.name`, or `null` if none is stored.
  FutureOr<String?> readSelectedEnvironmentName();

  /// Persists the selected [name].
  FutureOr<void> writeSelectedEnvironmentName(String name);

  /// Reads persisted feature flag overrides.
  FutureOr<Map<String, bool>> readFeatureOverrides();

  /// Persists [overrides] for feature flags.
  FutureOr<void> writeFeatureOverrides(Map<String, bool> overrides);

  /// Reads persisted configuration value overrides.
  FutureOr<Map<String, String>> readValueOverrides();

  /// Persists [overrides] for configuration values.
  FutureOr<void> writeValueOverrides(Map<String, String> overrides);

  /// Clears all persisted environment selections and overrides.
  FutureOr<void> clear();
}
