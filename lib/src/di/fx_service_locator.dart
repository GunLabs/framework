import 'getx_service_locator.dart';

/// Abstract service locator that decouples the framework from GetX DI.
///
/// By default, the framework uses GetX as its DI container. To substitute
/// your own (Riverpod, Provider, Injectable, etc.), call [use] before any
/// service is accessed:
///
/// ```dart
/// FxServiceLocator.use(MyCustomLocator());
/// ```
abstract class FxServiceLocator {
  static FxServiceLocator _instance = GetXServiceLocator();

  /// The active service locator. Defaults to [GetXServiceLocator].
  static FxServiceLocator get instance => _instance;

  /// Replace the default GetX locator with a custom implementation.
  static void use(FxServiceLocator locator) => _instance = locator;

  /// Returns the registered instance of [T], or `null` if not registered.
  T? find<T>();

  /// Returns `true` if [T] is registered in the container.
  bool isRegistered<T>();
}
