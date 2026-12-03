import 'package:fluent_environment/src/api/environment_api_impl.dart';
import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';

/// Registers the environment dependencies.
class EnvironmentModule extends FluentModule {
  const EnvironmentModule({
    required this.environment,
    this.availableEnvironments = const [],
    this.resetServices = const [],
  });

  final Environment environment;
  final List<Environment> availableEnvironments;
  final List<void Function(EnvironmentApi)> resetServices;

  @override
  void onCreate(Registry registry) {
    registry
      ..registerLazySingleton<EnvironmentApi>(
        (it) {
          final environments = availableEnvironments.isEmpty
              ? [environment]
              : [
                  if (!availableEnvironments.contains(environment)) environment,
                  ...availableEnvironments,
                ];

          final api = EnvironmentApiImpl(
            environment,
            environments,
            it,
          );

          for (final resetService in resetServices) {
            resetService(api);
          }

          return api;
        },
      )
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
