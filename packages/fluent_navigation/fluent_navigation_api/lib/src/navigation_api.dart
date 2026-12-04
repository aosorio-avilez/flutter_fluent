import 'package:flutter/widgets.dart';

/// Public contract for Fluent navigation operations.
///
/// Decouples feature modules from concrete router implementations and supports
/// both named-route and location/deep-link navigation.
abstract class NavigationApi {
  /// Creates a [NavigationApi].
  const new();

  /// Navigates to a named route with optional path [params], [queryParams],
  /// and an [extra] payload.
  void navigateTo(
    String routeName, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
    Object? extra,
  });

  /// Navigates directly to a URI [location] (e.g. `/orders/42?tab=items`),
  /// replacing the current navigation stack.
  void navigateToLocation(String location, {Object? extra});

  /// Pushes a named route onto the navigation stack and returns an optional
  /// result of type [T].
  Future<T?> pushTo<T>(
    String routeName, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
    Object? extra,
  });

  /// Pushes a URI [location] onto the navigation stack and returns an optional
  /// result of type [T].
  Future<T?> pushLocation<T>(String location, {Object? extra});

  /// Replaces the current route with a named route.
  Future<void> replaceWith(
    String routeName, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
    Object? extra,
  });

  /// Replaces the current route with a URI [location].
  Future<void> replaceLocation(String location, {Object? extra});

  /// Returns `true` if the current route can be popped.
  bool canPop();

  /// Pops the top route off the stack with an optional [result].
  void pop<T>([T? result]);

  /// Pops routes until reaching [routeName].
  void popUntil(String routeName);

  /// The [RouterConfig] passed to `MaterialApp.router`.
  RouterConfig<Object> get router;

  /// The root [GlobalKey<NavigatorState>] used by the router.
  GlobalKey<NavigatorState> get navigatorKey;

  /// The current route path without query parameters (e.g. `/stations`).
  String get currentPath;

  /// The full current location/URI including query parameters
  /// (e.g. `/stations?filter=active`).
  String get currentLocation;

  /// A [Listenable] that notifies listeners whenever the active route changes.
  Listenable get routeListenable;
}
