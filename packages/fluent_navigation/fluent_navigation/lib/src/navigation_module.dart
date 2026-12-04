import 'package:fluent_navigation/src/api/internal_navigation_api.dart';
import 'package:fluent_navigation/src/api/internal_navigation_api_impl.dart';
import 'package:fluent_navigation/src/api/navigation_api_impl.dart';
import 'package:fluent_navigation/src/utils/fluent_navigator_observer.dart';
import 'package:fluent_navigation_api/fluent_navigation_api.dart';
import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Default root [GlobalKey<NavigatorState>] used when no custom
/// `navigatorKey` is provided to [NavigationModule].
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Registers and configures all Fluent navigation dependencies.
class NavigationModule extends FluentModule {
  /// Creates a [NavigationModule].
  const new({
    this.redirect,
    this.redirectWithState,
    this.errorBuilder,
    this.navigatorKey,
    this.observers = const <NavigatorObserver>[],
    this.initialLocation = '/',
    this.optionURLReflectsImperativeAPIs = true,
    this.refreshListenable,
    this.debugLogDiagnostics = false,
  });

  /// Location-only redirect callback. Ignored if [redirectWithState] is set.
  final String? Function(String? location)? redirect;

  /// Full [GoRouter] redirect callback with access to [BuildContext] and
  /// [GoRouterState].
  final String? Function(BuildContext context, GoRouterState state)?
  redirectWithState;

  /// Optional custom error page builder passed to `GoRouter.errorBuilder`.
  final Widget Function(BuildContext context, GoRouterState state)?
  errorBuilder;

  /// Optional custom root navigator key. Defaults to [rootNavigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Additional [NavigatorObserver] instances attached to [GoRouter].
  final List<NavigatorObserver> observers;

  /// The initial location of the app. Defaults to `'/'`.
  final String initialLocation;

  /// Whether URLs should reflect imperative navigation APIs.
  final bool optionURLReflectsImperativeAPIs;

  /// A [Listenable] that triggers a route refresh when notified.
  final Listenable? refreshListenable;

  /// Enables [GoRouter] diagnostic logging when `true`.
  final bool debugLogDiagnostics;

  @override
  void onCreate(Registry registry) {
    GoRouter.optionURLReflectsImperativeAPIs = optionURLReflectsImperativeAPIs;
    final effectiveKey = navigatorKey ?? rootNavigatorKey;

    registry
      ..registerLazySingleton<FluentNavigatorObserver>(
        (it) => FluentNavigatorObserver(),
      )
      ..registerLazySingleton<GoRouter>((it) {
        return GoRouter(
          initialLocation: initialLocation,
          navigatorKey: effectiveKey,
          observers: <NavigatorObserver>[
            it<FluentNavigatorObserver>(),
            ...observers,
          ],
          routes: it<InternalNavigationApi>().getRegisteredRoutes(),
          redirect: (context, state) {
            if (redirectWithState != null) {
              return redirectWithState!(context, state);
            }
            return redirect?.call(state.uri.toString());
          },
          errorBuilder: errorBuilder,
          refreshListenable: refreshListenable,
          debugLogDiagnostics: debugLogDiagnostics,
        );
      })
      ..registerSingleton<InternalNavigationApi>(InternalNavigationApiImpl.new)
      // Use lazy singleton to defer initialization
      // until the API is actually used.
      ..registerLazySingleton<NavigationApi>(
        (it) => NavigationApiImpl(
          it<GoRouter>(),
          effectiveKey,
          it<FluentNavigatorObserver>(),
        ),
      );
  }

  @override
  void onStop() {
    try {
      final api = Fluent.get<NavigationApi>();
      if (api is NavigationApiImpl) {
        api.dispose();
      }
    } on Object {
      // Ignore if NavigationApi was not instantiated.
    }

    try {
      Fluent.get<GoRouter>().dispose();
    } on Object {
      // Ignore if GoRouter was not instantiated.
    }

    try {
      Fluent.get<FluentNavigatorObserver>().dispose();
    } on Object {
      // Ignore if FluentNavigatorObserver was not instantiated.
    }
  }
}
