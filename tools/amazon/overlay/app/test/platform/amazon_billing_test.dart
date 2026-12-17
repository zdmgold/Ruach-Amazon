import 'package:flutter_test/flutter_test.dart';
import 'package:ruach/core/ports/billing_port.dart';
import 'package:ruach/platform/billing_service.dart';

import '../support/fakes.dart';

void main() {
  test('Amazon build never grants Remove Ads and says it is unavailable', () async {
    final FakeKeyValueStore cache = FakeKeyValueStore()..values[BillingService.cacheKey] = 'true';
    final BillingService billing = BillingService(cache);
    expect(await billing.ownsRemoveAds(), isFalse);
    expect(cache.values[BillingService.cacheKey], 'false');
    expect(await billing.buyRemoveAds(), PurchaseResult.unavailable);
    expect(await billing.restore(), isFalse);
    expect(await billing.priceText(), isNull);
  });
}
