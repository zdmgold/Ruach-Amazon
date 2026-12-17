import 'package:ruach/core/ports/billing_port.dart';
import 'package:ruach/core/ports/file_store.dart';

/// Amazon Appstore build: Remove Ads is not sold here yet, so there is no
/// store billing at all. The purchase screen says so; ownership is never
/// granted, and a leftover "owned" flag from another build is cleared.
final class BillingService implements BillingPort {
  BillingService(this._cache, {this.onError});

  static const String cacheKey = 'adsRemoved';

  final KeyValueStore _cache;
  final void Function(String message)? onError;

  @override
  Future<bool> ownsRemoveAds() async {
    try {
      await _cache.setString(cacheKey, 'false');
    } on Object catch (error) {
      onError?.call('clearing the purchase flag failed: $error');
    }
    return false;
  }

  @override
  Future<PurchaseResult> buyRemoveAds() async => PurchaseResult.unavailable;

  @override
  Future<bool> restore() async => false;

  @override
  Future<String?> priceText() async => null;
}
