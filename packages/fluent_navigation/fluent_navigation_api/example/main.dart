import 'package:fluent_navigation_api/fluent_navigation_api.dart';
import 'package:flutter/widgets.dart';

/// Minimal in-memory [NavigationApi] demonstrating the 2.0.0 contract.
class InMemoryNavigationApi extends NavigationApi {
  /// Creates an [InMemoryNavigationApi].
  new();

  final _notifier = ValueNotifier<String>('/');
  final _key = GlobalKey<NavigatorState>();
  final _stack = <String>['/'];

  @override
  RouterConfig<Object> get router => throw UnimplementedError();

  @override
  GlobalKey<NavigatorState> get navigatorKey => _key;

  @override
  String get currentPath => Uri.parse(_stack.last).path;

  @override
  String get currentLocation => _stack.last;

  @override
  Listenable get routeListenable => _notifier;

  @override
  void navigateTo(
    String routeName, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
    Object? extra,
  }) {
    navigateToLocation('/$routeName');
  }

  @override
  void navigateToLocation(String location, {Object? extra}) {
    _stack
      ..clear()
      ..add(location);
    _notifier.value = location;
  }

  @override
  Future<T?> pushTo<T>(
    String routeName, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
    Object? extra,
  }) => pushLocation<T>('/$routeName', extra: extra);

  @override
  Future<T?> pushLocation<T>(String location, {Object? extra}) async {
    _stack.add(location);
    _notifier.value = location;
    return null;
  }

  @override
  Future<void> replaceWith(
    String routeName, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
    Object? extra,
  }) => replaceLocation('/$routeName', extra: extra);

  @override
  Future<void> replaceLocation(String location, {Object? extra}) async {
    if (_stack.isNotEmpty) _stack.removeLast();
    _stack.add(location);
    _notifier.value = location;
  }

  @override
  bool canPop() => _stack.length > 1;

  @override
  void pop<T>([T? result]) {
    if (canPop()) {
      _stack.removeLast();
      _notifier.value = _stack.last;
    }
  }

  @override
  void popUntil(String routeName) {
    while (canPop() && currentPath != '/$routeName') {
      _stack.removeLast();
    }
    _notifier.value = _stack.last;
  }
}

void main() {
  final nav = InMemoryNavigationApi()
    ..navigateToLocation('/orders/42?tab=items');
  // Prints: /orders/42?tab=items
  // ignore: avoid_print
  print(nav.currentLocation);
}
