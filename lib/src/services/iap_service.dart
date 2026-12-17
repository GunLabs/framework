import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:in_app_purchase/in_app_purchase.dart';
import '../di/fx_service_locator.dart';

import 'log_service.dart';

/// StoreKit 明确返回「当前不能购买」。超时、查空和部分商品缺失不是这种情况。
class IapStoreUnavailable implements Exception {
  const IapStoreUnavailable();

  @override
  String toString() => 'In-app purchases are not available';
}

class IapService {

  static final IapService _default = IapService._internal();
  IapService._internal();
  static IapService get instance =>
      FxServiceLocator.instance.find<IapService>() ?? _default;
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  /// `isAvailable` 挂起上限。支付能力查询本身不该拖过这一档。
  static const Duration availabilityTimeout = Duration(seconds: 10);

  /// 商品目录超时。卸载后第一次向沙盒拉目录可能超过 10 秒，这里单独放宽。
  static const Duration productQueryTimeout = Duration(seconds: 25);

  Future<List<ProductDetails>> queryProducts(Set<String> productIds) async {
    LogService.instance.info('IapService', 'queryProducts: $productIds');
    try {
      final bool isAvailable = await _inAppPurchase
          .isAvailable()
          .timeout(availabilityTimeout);
      if (!isAvailable) {
        throw const IapStoreUnavailable();
      }
      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails(productIds)
          .timeout(productQueryTimeout);
      return productsFromQueryResponse(response);
    } catch (e, st) {
      LogService.instance.error('IapService', 'queryProducts failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// 查到的商品留下。一个 id 缺失不再把已经返回的商品整表丢掉。
  /// 一个都没返回则抛出，调用方按暂时失败处理，而不是商店不可用。
  @visibleForTesting
  static List<ProductDetails> productsFromQueryResponse(
    ProductDetailsResponse response,
  ) {
    if (response.productDetails.isEmpty) {
      final detail =
          response.error?.message ?? response.notFoundIDs.join(', ');
      throw Exception('Products not found: $detail');
    }
    if (response.notFoundIDs.isNotEmpty) {
      LogService.instance.warn(
        'IapService',
        'Products missing, keeping the ones returned: ${response.notFoundIDs}',
      );
    }
    return response.productDetails;
  }

  /// 购买非消耗品
  /// [userName] 可选，某些平台需要传入以绑定用户
  /// 购买结果通过 InAppPurchase.instance.purchaseStream 监听
  Future<void> buyNonConsumable(
    ProductDetails product, {
    String? userId,
    String? appAccountToken,
  }) async {
    try {
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: product,
        applicationUserName: appAccountToken ?? userId,
      );
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e, st) {
      LogService.instance.error('IapService', 'buyNonConsumable failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// 购买消耗品
  /// [userName] 可选，某些平台需要传入以绑定用户
  /// 购买结果通过 InAppPurchase.instance.purchaseStream 监听
  Future<void> buyConsumable(
    ProductDetails product, {
    String? userId,
    String? appAccountToken,
  }) async {
    try {
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: product,
        applicationUserName: appAccountToken ?? userId,
      );
      await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
    } catch (e, st) {
      LogService.instance.error('IapService', 'buyConsumable failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// 恢复购买（仅针对非消耗品）
  /// 结果通过 InAppPurchase.instance.purchaseStream 监听
  Future<void> restorePurchases() async {
    try {
      await _inAppPurchase.restorePurchases();
    } catch (e, st) {
      LogService.instance.error('IapService', 'restorePurchases failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// 完成交易（仅针对 iOS）
  /// Android 平台不需要调用
  Future<void> completePurchase(PurchaseDetails purchase) async {
    try {
      await _inAppPurchase.completePurchase(purchase);
    } catch (e, st) {
      LogService.instance.error('IapService', 'completePurchase failed', error: e, stackTrace: st);
      rethrow;
    }
  }

}
