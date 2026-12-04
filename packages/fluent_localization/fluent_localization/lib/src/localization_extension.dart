import 'package:fluent_localization_api/fluent_localization_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:flutter/widgets.dart';

/// Convenience localization helpers on [BuildContext].
extension LocalizationExtension on BuildContext {
  /// Translates [key] using the registered [LocalizationApi].
  String tr(String key, {Map<String, String>? args}) {
    return Fluent.get<LocalizationApi>().translate(this, key, args: args);
  }

  /// Translates a pluralized [key] for [count] using the registered
  /// [LocalizationApi].
  String trPlural(String key, num count, {Map<String, String>? args}) {
    return Fluent.get<LocalizationApi>().translatePlural(
      this,
      key,
      count,
      args: args,
    );
  }
}
