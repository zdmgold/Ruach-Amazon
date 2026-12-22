// Amazon build: the AdMob ids live here (and the app id in tools/amazon/admob_app_id.txt),
// separate from the Google Play build. These are the production ids for the
// Amazon Appstore app (AdMob app "Ruach: Bible Car Racing Game", Android).
import 'package:ruach/core/build_flags.dart';

/// AdMob ids. The sample ids are Google's, copied from the example app of the
/// google_mobile_ads package (version 9.2.0) and its iOS Info.plist.
final class AdUnits {
  const AdUnits({
    required this.appId,
    required this.banner,
    required this.interstitial,
    required this.rewarded,
  });

  /// Production ids for Android (the Amazon build).
  static const AdUnits android = AdUnits(
    appId: 'ca-app-pub-2731774500195310~1118752229',
    banner: 'ca-app-pub-2731774500195310/2020770356',
    interstitial: 'ca-app-pub-2731774500195310/7048213247',
    rewarded: 'ca-app-pub-2731774500195310/4010986368',
  );

  /// Google's sample ids. Test APKs (emulator runs in CI) use these, so
  /// automated runs never request real ads.
  static const AdUnits sample = AdUnits(
    appId: 'ca-app-pub-3940256099942544~3347511713',
    banner: 'ca-app-pub-3940256099942544/9214589741',
    interstitial: 'ca-app-pub-3940256099942544/1033173712',
    rewarded: 'ca-app-pub-3940256099942544/5224354917',
  );

  /// The shared boot code asks for this name. In the Amazon build it is the
  /// production set, except in test APKs.
  static const AdUnits androidTest = testBuild ? sample : android;

  /// Google's sample ids for iOS.
  static const AdUnits iosTest = AdUnits(
    appId: 'ca-app-pub-3940256099942544~1458002511',
    banner: 'ca-app-pub-3940256099942544/2435281174',
    interstitial: 'ca-app-pub-3940256099942544/4411468910',
    rewarded: 'ca-app-pub-3940256099942544/1712485313',
  );

  final String appId;

  /// Adaptive banner unit.
  final String banner;
  final String interstitial;
  final String rewarded;

  /// True while these are Google's sample ids.
  bool get isTest => appId.startsWith('ca-app-pub-3940256099942544');
}
