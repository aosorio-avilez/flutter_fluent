import 'dart:async';

import 'package:fluent_environment/src/api/environment_api_impl.dart';
import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';

/// Registers the environment dependencies and optional persistence.
class EnvironmentModule extends FluentModule {
  /// Creates an [EnvironmentModule].
  const new({
    required this.environment,
    this.availableEnvironments = const <Environment>[],
    this.resetServices = const <void Function(EnvironmentApi)>[],
    this.storage,
  });

  /// The initial [Environment] when no persisted selection exists.
  final Environment environment;

  /// Available environments that can be switched from the inspector.
  final List<Environment> availableEnvironments;

  /// Callbacks used to register services to reset when the environment changes.
  final List<void Function(EnvironmentApi)> resetServices;

  /// Optional persistence backend for remembering QA selections and overrides.
  final EnvironmentStorage? storage;

  @override
  FutureOr<void> onCreate(Registry registry) async {
    final environments = availableEnvironments.isEmpty
        ? <Environment>[environment]
        : <Environment>[
            if (!availableEnvironments.contains(environment)) environment,
            ...availableEnvironments,
          ];

    var initialEnvironment = environment;
    var initialFeatureOverrides = const <String, bool>{};
    var initialValueOverrides = const <String, String>{};

    final storage = this.storage;
    if (storage != null) {
      final savedName = await storage.readSelectedEnvironmentName();
      if (savedName != null) {
        for (final env in environments) {
          if (env.name == savedName) {
            initialEnvironment = env;
            break;
          }
        }
      }
      initialFeatureOverrides = await storage.readFeatureOverrides();
      initialValueOverrides = await storage.readValueOverrides();
    }

    registry
      ..registerLazySingleton<EnvironmentApi>((it) {
        final api = EnvironmentApiImpl(
          initialEnvironment,
          environments,
          it,
          storage: storage,
          initialFeatureOverrides: initialFeatureOverrides,
          initialValueOverrides: initialValueOverrides,
        );

        for (final resetService in resetServices) {
          resetService(api);
        }

        return api;
      })
      ..registerFactory<Environment>((it) => it<EnvironmentApi>().environment);
  }

  @override
  void onStop() {
    try {
      final api = Fluent.get<EnvironmentApi>();
      if (api is EnvironmentApiImpl) {
        api.dispose();
      }
    } on Object {
      // Ignore if EnvironmentApi was never instantiated or already reset.
    }
  }
}
