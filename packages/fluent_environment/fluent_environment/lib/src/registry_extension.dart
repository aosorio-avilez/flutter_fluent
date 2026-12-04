import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';

/// Typedef for the list of [EnvironmentAction]s registered in the [Registry].
typedef FluentEnvironmentActions = List<EnvironmentAction>;

/// Extension on [Registry] to register custom actions for the environment
/// inspector.
extension RegistryExtension on Registry {
  /// Registers an [action] that will be available in the environment inspector.
  void registerEnvironmentAction(EnvironmentAction action) {
    if (!isRegistered<FluentEnvironmentActions>()) {
      registerSingleton<FluentEnvironmentActions>(
        (it) => <EnvironmentAction>[],
      );
    }
    get<FluentEnvironmentActions>().add(action);
  }
}
