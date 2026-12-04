import 'package:fluent_localization/src/api/localization_api_impl.dart';
import 'package:fluent_localization_api/fluent_localization_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:flutter/widgets.dart';

/// Registers and configures Fluent localization dependencies.
class LocalizationModule extends FluentModule {
  /// Creates a [LocalizationModule].
  ///
  /// Optionally sets an [initialLocale] before delegates are built.
  const new({this.initialLocale});

  /// Optional initial locale applied to [LocalizationApi].
  final Locale? initialLocale;

  @override
  void onCreate(Registry registry) {
    registry.registerLazySingleton<LocalizationApi>(
      (it) => LocalizationApiImpl(initialLocale: initialLocale),
    );
  }
}
