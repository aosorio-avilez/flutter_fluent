import 'package:fluent_logger_api/fluent_logger_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:flutter_fluent_logger/src/api/logger_api_impl.dart';
import 'package:flutter_fluent_logger/src/api/no_op_logger_api_impl.dart';
import 'package:flutter_fluent_logger/src/logger_config.dart';
import 'package:loggy/loggy.dart';

/// {@template logger_module}
/// A [FluentModule] that provides logging capabilities using `loggy` and
/// optional release-safe [LogObserver]s.
///
/// In non-product builds when `LoggerConfig.enableLog` is `true`, initializes
/// `loggy` with `PrettyPrinter` and registers [Loggy] and [LoggerApi].
/// In release builds (`dart.vm.product`), `PrettyPrinter` is tree-shaken away;
/// if `LoggerConfig.observers` are provided, [LoggerApi] still dispatches
/// structured records to those observers, otherwise a [NoOpLoggerApiImpl] is
/// registered for zero runtime cost.
/// {@endtemplate}
class LoggerModule extends FluentModule {
  /// {@macro logger_module}
  const new({LoggerConfig? config}) : config = config ?? const LoggerConfig();

  /// The configuration for the logger module.
  final LoggerConfig config;

  @override
  void onCreate(Registry registry) {
    const isProduct = bool.fromEnvironment('dart.vm.product');
    final shouldPrintToConsole = config.enableLog && !isProduct;
    final hasObservers = config.observers.isNotEmpty;

    Loggy.initLoggy(
      logPrinter: shouldPrintToConsole
          ? const PrettyPrinter()
          : const DisabledPrinter(),
    );

    if (shouldPrintToConsole) {
      registry
        ..registerLazySingleton<Loggy>((_) => Loggy(config.globalLogName))
        ..registerLazySingleton<LoggerApi>(
          (it) => LoggerApiImpl(
            it<Loggy>(),
            observers: config.observers,
            minLevel: config.minLevel,
            loggerName: config.globalLogName,
          ),
        );
    } else if (hasObservers) {
      registry.registerLazySingleton<LoggerApi>(
        (_) => LoggerApiImpl(
          null,
          observers: config.observers,
          minLevel: config.minLevel,
          loggerName: config.globalLogName,
        ),
      );
    } else {
      registry.registerLazySingleton<LoggerApi>(
        (_) => const NoOpLoggerApiImpl(),
      );
    }
  }
}

/// A [LoggyPrinter] that does nothing, effectively disabling logging output.
class DisabledPrinter extends LoggyPrinter {
  /// Creates a [DisabledPrinter].
  const new();

  @override
  void onLog(LogRecord record) {
    // Do nothing
  }
}
