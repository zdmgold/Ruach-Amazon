import 'package:flutter_test/flutter_test.dart';
import 'package:ruach/core/config/ad_units.dart';
import 'package:ruach/core/config/app_config.dart';

void main() {
  test('the Amazon build uses the production AdMob ids', () {
    const AdUnits u = AdUnits.androidTest;
    expect(u.isTest, isFalse);
    expect(u.appId, contains('~'));
    for (final String id in <String>[u.banner, u.interstitial, u.rewarded]) {
      expect(id, startsWith('ca-app-pub-2731774500195310/'));
    }
    expect(u.appId, startsWith('ca-app-pub-2731774500195310~'));
  });

  test('identity constants match the locked decisions', () {
    expect(AppConfig.applicationId, 'com.zdmgold.ruach');
    expect(AppConfig.supportEmail, 'stmakarios@gmail.com');
    expect(AppConfig.storeTitle.length, lessThan(30));
  });

  test('flag and pack addresses are empty until the site address is set', () {
    expect(AppConfig.siteBase.isEmpty, AppConfig.flagsUrl.isEmpty);
    expect(AppConfig.siteBase.isEmpty, AppConfig.packManifestUrl.isEmpty);
  });
}
