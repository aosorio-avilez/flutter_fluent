import 'dart:async';

import 'package:fluent_environment/src/registry_extension.dart';
import 'package:fluent_environment/src/widgets/environment_inspector.dart';
import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Concrete implementation of [EnvironmentApi].
class EnvironmentApiImpl extends EnvironmentApi {
  /// Creates an [EnvironmentApiImpl].
  new(
    Environment environment,
    this.availableEnvironments,
    this.registry, {
    this._storage,
    Map<String, bool> initialFeatureOverrides = const <String, bool>{},
    Map<String, String> initialValueOverrides = const <String, String>{},
  }) : _environmentNotifier = _EnvironmentNotifier(environment) {
    if (initialFeatureOverrides.isNotEmpty) {
      _featureOverrides.addAll(initialFeatureOverrides);
    }
    if (initialValueOverrides.isNotEmpty) {
      _valueOverrides.addAll(initialValueOverrides);
    }
  }

  final _EnvironmentNotifier _environmentNotifier;
  final EnvironmentStorage? _storage;

  /// The [Registry] used to resolve registered actions and reset services.
  final Registry registry;

  final List<void Function()> _resetters = <void Function()>[];
  final Map<String, bool> _featureOverrides = <String, bool>{};
  final Map<String, String> _valueOverrides = <String, String>{};
  final List<EnvironmentAction> _actions = <EnvironmentAction>[];

  @override
  final List<Environment> availableEnvironments;

  @override
  Environment get environment => _environmentNotifier.value;

  @override
  ValueListenable<Environment> get environmentNotifier => _environmentNotifier;

  @override
  void updateEnvironment(Environment environment) {
    _featureOverrides.clear();
    _valueOverrides.clear();
    _environmentNotifier.value = environment;
    _resetDependentServices();
    final storage = _storage;
    if (storage != null) {
      unawaited(
        Future.value(storage.writeSelectedEnvironmentName(environment.name)),
      );
      unawaited(Future.value(storage.writeFeatureOverrides(const {})));
      unawaited(Future.value(storage.writeValueOverrides(const {})));
    }
  }

  @override
  void registerAction(EnvironmentAction action) {
    _actions.add(action);
    _environmentNotifier.refresh();
  }

  @override
  List<EnvironmentAction> get registeredActions {
    final actions = <EnvironmentAction>[];
    if (registry.isRegistered<FluentEnvironmentActions>()) {
      actions.addAll(registry.get<FluentEnvironmentActions>());
    }
    actions.addAll(_actions);
    return actions;
  }

  @override
  void registerResetService<T extends Object>() {
    _resetters.add(() => registry.resetLazySingleton<T>());
  }

  @override
  bool isFeatureEnabled(String key) {
    return _featureOverrides[key] ?? environment.features[key] ?? false;
  }

  @override
  void setFeatureFlag(String key, {required bool value}) {
    _featureOverrides[key] = value;
    _environmentNotifier.refresh();
    final storage = _storage;
    if (storage != null) {
      unawaited(Future.value(storage.writeFeatureOverrides(featureOverrides)));
    }
  }

  @override
  Map<String, bool> get featureOverrides =>
      Map<String, bool>.unmodifiable(_featureOverrides);

  @override
  String? getValue(String key, {String? defaultValue}) {
    return _valueOverrides[key] ?? environment.values[key] ?? defaultValue;
  }

  @override
  Map<String, String> get effectiveValues {
    return Map<String, String>.unmodifiable(<String, String>{
      ...environment.values,
      ..._valueOverrides,
    });
  }

  @override
  Map<String, String> get valueOverrides =>
      Map<String, String>.unmodifiable(_valueOverrides);

  @override
  void setValueOverride(String key, String value) {
    _valueOverrides[key] = value;
    _environmentNotifier.refresh();
    _resetDependentServices();
    final storage = _storage;
    if (storage != null) {
      unawaited(Future.value(storage.writeValueOverrides(valueOverrides)));
    }
  }

  @override
  void removeValueOverride(String key) {
    if (_valueOverrides.remove(key) == null) return;
    _environmentNotifier.refresh();
    _resetDependentServices();
    final storage = _storage;
    if (storage != null) {
      unawaited(Future.value(storage.writeValueOverrides(valueOverrides)));
    }
  }

  @override
  void clearOverrides() {
    if (_featureOverrides.isEmpty && _valueOverrides.isEmpty) return;
    final hadValueOverrides = _valueOverrides.isNotEmpty;
    _featureOverrides.clear();
    _valueOverrides.clear();
    _environmentNotifier.refresh();
    if (hadValueOverrides) {
      _resetDependentServices();
    }
    final storage = _storage;
    if (storage != null) {
      unawaited(Future.value(storage.writeFeatureOverrides(const {})));
      unawaited(Future.value(storage.writeValueOverrides(const {})));
    }
  }

  void _resetDependentServices() {
    for (final reset in _resetters) {
      reset();
    }
  }

  @override
  Future<void> showInspector(
    BuildContext context, {
    String? configValuesLabel,
    String? noValuesLabel,
    GlobalKey<NavigatorState>? navigatorKey,
  }) {
    final effectiveContext = navigatorKey?.currentContext ?? context;

    return showModalBottomSheet<void>(
      context: effectiveContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return EnvironmentInspector(
          environmentApi: this,
          configValuesLabel: configValuesLabel ?? 'Configuration Values',
          noValuesLabel: noValuesLabel ?? 'No configuration values defined.',
        );
      },
    );
  }

  /// Disposes internal resources such as [environmentNotifier].
  void dispose() {
    _environmentNotifier.dispose();
  }
}

class _EnvironmentNotifier extends ValueNotifier<Environment> {
  new(super._value);

  void refresh() => notifyListeners();
}
