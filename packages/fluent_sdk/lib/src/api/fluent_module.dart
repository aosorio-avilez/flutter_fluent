import 'dart:async';

import 'package:fluent_sdk/fluent_sdk.dart';

/// Thrown when a [FluentModule] declares [FluentModule.dependencies] that have
/// not been initialized prior to building the module.
class MissingModuleDependencyException implements Exception {
  /// Creates a [MissingModuleDependencyException].
  const new({required this.moduleType, required this.missingDependencies});

  /// The [FluentModule] type whose dependencies were not satisfied.
  final Type moduleType;

  /// The list of required [FluentModule] types missing from the build order.
  final List<Type> missingDependencies;

  @override
  String toString() {
    final missing = missingDependencies.join(', ');
    return 'MissingModuleDependencyException: $moduleType requires '
        '[$missing] to be built first.';
  }
}

/// Base contract for feature modules orchestrated by [Fluent].
abstract class FluentModule {
  /// Creates a [FluentModule].
  const new();

  /// Optional list of [FluentModule] types that must be initialized before
  /// this module is built.
  List<Type> get dependencies => const <Type>[];

  /// Builds the module.
  ///
  /// This method is called by [Fluent] to build the module. It takes
  /// a single argument, [registry], which is the [Registry] instance
  /// used to register objects.
  ///
  /// It returns a [FutureOr] that completes when the module has been
  /// built.
  ///
  /// You should call [Registry.registerFactory], [Registry.registerSingleton],
  /// or [Registry.registerLazySingleton] to register objects with the
  /// [Registry].
  ///
  /// You can also call [Registry.allowReassignment] to allow objects
  /// to be reassigned.
  FutureOr<void> onCreate(Registry registry);

  /// Called after all modules have been built.
  ///
  /// Use this method to execute logic that requires other modules to be
  /// registered, such as initializing services that depend on others.
  FutureOr<void> onStart() {}

  /// Called before the registry or scope is reset.
  ///
  /// Use this method to dispose of resources, close streams, or perform
  /// cleanup tasks.
  FutureOr<void> onStop() {}
}
