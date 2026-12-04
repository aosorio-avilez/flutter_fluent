import 'dart:async';

import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:get_it/get_it.dart';

/// Concrete implementation of [Registry] using [GetIt] as the backend engine.
class FluentRegistry implements Registry {
  final GetIt _getIt = GetIt.instance;

  @override
  @pragma('vm:prefer-inline')
  void allowReassignment({required bool allow}) {
    _getIt.allowReassignment = allow;
  }

  @override
  @pragma('vm:prefer-inline')
  bool isRegistered<T extends Object>({String? instanceName}) =>
      _getIt.isRegistered<T>(instanceName: instanceName);

  @override
  @pragma('vm:prefer-inline')
  T get<T extends Object>({String? instanceName}) =>
      _getIt.get<T>(instanceName: instanceName);

  @override
  @pragma('vm:prefer-inline')
  T call<T extends Object>({String? instanceName}) =>
      get<T>(instanceName: instanceName);

  @override
  @pragma('vm:prefer-inline')
  void registerFactory<T extends Object>(
    T Function(Registry i) factoryFunction, {
    String? instanceName,
  }) {
    _getIt.registerFactory<T>(
      () => factoryFunction(this),
      instanceName: instanceName,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  void registerLazySingleton<T extends Object>(
    T Function(Registry i) factoryFunction, {
    String? instanceName,
    FutureOr<dynamic> Function(T param)? dispose,
  }) {
    _getIt.registerLazySingleton<T>(
      () => factoryFunction(this),
      instanceName: instanceName,
      dispose: dispose,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  void registerSingleton<T extends Object>(
    T Function(Registry i) factoryFunction, {
    String? instanceName,
    FutureOr<dynamic> Function(T param)? dispose,
  }) {
    _getIt.registerSingleton<T>(
      factoryFunction(this),
      instanceName: instanceName,
      dispose: dispose,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  void resetLazySingleton<T extends Object>({
    T? instance,
    String? instanceName,
    void Function(T)? disposingFunction,
  }) {
    final result = _getIt.resetLazySingleton<T>(
      instance: instance,
      instanceName: instanceName,
      disposingFunction: disposingFunction,
    );
    if (result is Future<void>) {
      unawaited(result);
    }
  }

  @override
  @pragma('vm:prefer-inline')
  void unregister<T extends Object>({
    T? instance,
    String? instanceName,
    void Function(T)? disposingFunction,
  }) {
    final result = _getIt.unregister<T>(
      instance: instance,
      instanceName: instanceName,
      disposingFunction: disposingFunction,
    );
    if (result is Future<void>) {
      unawaited(result);
    }
  }
}
