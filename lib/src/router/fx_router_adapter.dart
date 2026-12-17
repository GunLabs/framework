import 'getx_router_adapter.dart';

/// Abstract router adapter that decouples the framework from GetX navigation.
///
/// By default, [RouteService] delegates to GetX. To substitute your own
/// routing solution (go_router, auto_route, Navigator 2.0, etc.), call
/// [use] before any navigation occurs:
///
/// ```dart
/// FxRouterAdapter.use(MyGoRouterAdapter());
/// ```
abstract class FxRouterAdapter {
  static FxRouterAdapter _instance = GetXRouterAdapter();

  /// The active router adapter. Defaults to [GetXRouterAdapter].
  static FxRouterAdapter get instance => _instance;

  /// Replace the default GetX adapter with a custom implementation.
  static void use(FxRouterAdapter adapter) => _instance = adapter;

  /// Push [page] onto the navigation stack.
  Future<T?> to<T>(dynamic page, {bool preventDuplicates = true});

  /// Push a named route, optionally replacing the current route or the full stack.
  Future<T?> toNamed<T>(
    String routeName, {
    dynamic arguments,
    bool preventDuplicates = true,
  });

  /// Replace the current route with a named route.
  Future<T?> offNamed<T>(String routeName, {dynamic arguments, bool preventDuplicates = true});

  /// Clear the entire navigation stack and push a named route.
  Future<T?> offAllNamed<T>(String routeName, {dynamic arguments});

  /// Pop the current route, optionally returning [result].
  void back<T>({T? result});
}
