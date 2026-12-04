import 'dart:async';

import 'package:fluent_sdk/src/api/fluent_module.dart';
import 'package:fluent_sdk/src/api/registry.dart';
import 'package:fluent_sdk/src/fluent_registry.dart';
import 'package:get_it/get_it.dart';

/// The core facade of the Fluent ecosystem.
///
/// Acts as a centralized Service Locator and Module Orchestrator.
class Fluent {
  new _();

  static final List<FluentModule> _modules = [];
  static final List<({String name, List<FluentModule> modules})>
  _scopedModules = [];

  static final Registry _registry = FluentRegistry();

  /// Builds a list of modules sequentially.
  ///
  /// Unlike [Future.wait], this ensures that modules are registered in the
  /// exact order they are provided. Validates [FluentModule.dependencies]
  /// before invoking `onCreate` and throws [MissingModuleDependencyException]
  /// if any required module has not been initialized yet.
  static Future<void> build(List<FluentModule> modules) async {
    final initializedTypes = <Type>{
      for (final m in _modules) m.runtimeType,
      for (final scope in _scopedModules)
        for (final m in scope.modules) m.runtimeType,
    };

    for (final module in modules) {
      _validateDependencies(module, initializedTypes);
      final result = module.onCreate(_registry);
      if (result is Future) {
        await result;
      }
      _modules.add(module);
      initializedTypes.add(module.runtimeType);
    }
    for (final module in modules) {
      final result = module.onStart();
      if (result is Future) {
        await result;
      }
    }
  }

  /// Pushes a new hierarchical dependency scope named [scopeName] and
  /// optionally builds [modules] inside that scope.
  ///
  /// Ideal for user-authenticated sessions that should be cleanly torn down
  /// on logout via [popScope] without resetting root modules.
  static Future<void> pushScope(
    String scopeName, {
    List<FluentModule> modules = const <FluentModule>[],
  }) async {
    final initializedTypes = <Type>{
      for (final m in _modules) m.runtimeType,
      for (final scope in _scopedModules)
        for (final m in scope.modules) m.runtimeType,
    };

    GetIt.instance.pushNewScope(scopeName: scopeName);
    final scopeModuleList = <FluentModule>[];
    _scopedModules.add((name: scopeName, modules: scopeModuleList));

    try {
      for (final module in modules) {
        _validateDependencies(module, initializedTypes);
        final result = module.onCreate(_registry);
        if (result is Future) {
          await result;
        }
        scopeModuleList.add(module);
        initializedTypes.add(module.runtimeType);
      }
      for (final module in modules) {
        final result = module.onStart();
        if (result is Future) {
          await result;
        }
      }
    } on Object {
      await popScope();
      rethrow;
    }
  }

  /// Pops the current dependency scope, running `onStop` in reverse order for
  /// all modules registered in that scope before disposing the scope.
  ///
  /// Does nothing if no scope is currently active.
  static Future<void> popScope() async {
    if (_scopedModules.isEmpty) {
      return;
    }

    final scope = _scopedModules.removeLast();

    Object? firstError;
    StackTrace? firstStackTrace;

    try {
      for (final module in scope.modules.reversed) {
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
      await GetIt.instance.popScope();
    }

    if (firstError != null && firstStackTrace != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace);
    }
  }

  /// Returns the name of the currently active scope, or `null` when at root.
  static String? get currentScopeName =>
      _scopedModules.isEmpty ? null : _scopedModules.last.name;

  /// Retrieves an instance of a registered object [T].
  ///
  /// Throws a [StateError] if the instance is not registered.
  @pragma('vm:prefer-inline')
  static T get<T extends Object>({String? instanceName}) {
    return GetIt.instance<T>(instanceName: instanceName);
  }

  /// Safely retrieves an instance of [T], returning `null` if not registered.
  @pragma('vm:prefer-inline')
  static T? maybeGet<T extends Object>({String? instanceName}) {
    final getIt = GetIt.instance;
    if (!getIt.isRegistered<T>(instanceName: instanceName)) return null;
    return getIt<T>(instanceName: instanceName);
  }

  /// Checks whether an instance of [T] is currently registered.
  @pragma('vm:prefer-inline')
  static bool isRegistered<T extends Object>({String? instanceName}) {
    return GetIt.instance.isRegistered<T>(instanceName: instanceName);
  }

  /// Registers a mock implementation for testing purposes.
  ///
  /// Uses a [try/finally] block to guarantee safety: even if registration fails,
  /// `allowReassignment` is restored to its previous state.
  @pragma('vm:prefer-inline')
  static void mock<T extends Object>(T mock, {String? instanceName}) {
    final previousAllowReassignment = GetIt.instance.allowReassignment;
    try {
      _registry
        ..allowReassignment(allow: true)
        ..registerSingleton<T>((_) => mock, instanceName: instanceName);
    } finally {
      _registry.allowReassignment(allow: previousAllowReassignment);
    }
  }

  /// Resets all active scopes and the root dependency container.
  ///
  /// Useful for `tearDown` in unit tests.
  static Future<void> reset() async {
    Object? firstError;
    StackTrace? firstStackTrace;

    try {
      while (_scopedModules.isNotEmpty) {
        try {
          await popScope();
        } on Object catch (error, stackTrace) {
          if (firstError == null) {
            firstError = error;
            firstStackTrace = stackTrace;
          }
        }
      }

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
      _scopedModules.clear();
      _modules.clear();
      await GetIt.instance.reset();
    }

    if (firstError != null && firstStackTrace != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace);
    }
  }

  static void _validateDependencies(
    FluentModule module,
    Set<Type> initializedTypes,
  ) {
    final deps = module.dependencies;
    if (deps.isEmpty) return;

    final missing = <Type>[
      for (final dep in deps)
        if (!initializedTypes.contains(dep)) dep,
    ];

    if (missing.isNotEmpty) {
      throw MissingModuleDependencyException(
        moduleType: module.runtimeType,
        missingDependencies: missing,
      );
    }
  }
}
