import 'dart:async';

import 'package:fluent_sdk/src/api/fluent_module.dart';
import 'package:fluent_sdk/src/api/registry.dart';
import 'package:fluent_sdk/src/fluent_registry.dart';
import 'package:get_it/get_it.dart';

/// The core facade of the Fluent ecosystem.
/// Acts as a centralized Service Locator and Module Orchestrator.
class Fluent {
  // Ocultamos el constructor para evitar instancias
  Fluent._();

  static final List<FluentModule> _modules = [];

  static final Registry _registry = FluentRegistry();

  /// Builds a list of modules sequentially.
  ///
  /// Unlike [Future.wait], this ensures that modules are registered in the
  /// exact order they are provided. This is crucial for dependencies
  /// (e.g., NetworkingModule must load before AuthModule).
  static Future<void> build(List<FluentModule> modules) async {
    for (final module in modules) {
      final result = module.onCreate(_registry);
      if (result is Future) {
        await result;
      }
      _modules.add(module);
    }
    for (final module in modules) {
      final result = module.onStart();
      if (result is Future) {
        await result;
      }
    }
  }

  /// Retrieves an instance of a registered object [T].
  ///
  /// Throws a [StateError] if the instance is not registered.
  @pragma('vm:prefer-inline')
  static T get<T extends Object>({String? instanceName}) {
    return GetIt.instance<T>(instanceName: instanceName);
  }

  /// Registers a mock implementation for testing purposes.
  ///
  /// Uses a [try/finally] block to guarantee safety: even if registration fails,
  /// [allowReassignment] will be restored to its previous state,
  /// preserving the integrity of the container.
  @pragma('vm:prefer-inline')
  static void mock<T extends Object>(T mock, {String? instanceName}) {
    final previousAllowReassignment = GetIt.instance.allowReassignment;
    try {
      _registry
        ..allowReassignment(allow: true)
        ..registerSingleton<T>((_) => mock, instanceName: instanceName);
    } finally {
      // Restore the container's previous reassignment setting.
      _registry.allowReassignment(allow: previousAllowReassignment);
    }
  }

  /// Resets the dependency container.
  ///
  /// Useful for [tearDown] in unit tests.
  static Future<void> reset() async {
    Object? firstError;
    StackTrace? firstStackTrace;

    try {
      for (final module in _modules.reversed) {
        try {
          final result = module.onStop();
          if (result is Future) {
            await result;
          }
        } on Object catch (error, stackTrace) {
          if (firstError == null) {
            firstError = error;
            firstStackTrace = stackTrace;
          }
        }
      }
    } finally {
      _modules.clear();
      await GetIt.instance.reset();
    }

    if (firstError != null && firstStackTrace != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace);
    }
  }
}
