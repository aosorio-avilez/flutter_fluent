import 'package:fluent_navigation_api/fluent_navigation_api.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeNavigationApi extends NavigationApi {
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
  }) => navigateToLocation('/$routeName');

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
  }) => pushLocation<T>('/$routeName');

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
  }) => replaceLocation('/$routeName');

  @override
  Future<void> replaceLocation(String location, {Object? extra}) async {
    _stack
      ..removeLast()
      ..add(location);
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
  void popUntil(String routeName) {}
}

void main() {
  group('NavigationApi contract', () {
    test('supports location navigation and routeListenable', () async {
      final api = _FakeNavigationApi();
      var notifications = 0;
      api.routeListenable.addListener(() => notifications++);

      api.navigateToLocation('/orders/42?tab=items');
      expect(api.currentPath, '/orders/42');
      expect(api.currentLocation, '/orders/42?tab=items');

      await api.pushLocation<void>('/orders/42/edit');
      expect(api.canPop(), isTrue);

      await api.replaceLocation('/orders/42/confirm');
      expect(api.currentLocation, '/orders/42/confirm');

      api.pop<void>();
      expect(api.currentLocation, '/orders/42?tab=items');
      expect(notifications, 4);
    });
  });
}
