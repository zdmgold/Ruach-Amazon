import 'package:ruach/core/ports/device_ports.dart';
import 'package:url_launcher/url_launcher.dart';

/// Amazon Appstore build: there is no in-app review sheet, so the rating ask
/// opens the game's own Amazon listing, where the player can rate it. The game
/// asks at most once, after a podium finish (blueprint section 3).
final class ReviewService implements ReviewPort {
  static final Uri _appstore = Uri.parse('amzn://apps/android?p=com.zdmgold.ruach');
  static final Uri _web = Uri.parse('https://www.amazon.com/gp/mas/dl/android?p=com.zdmgold.ruach');

  @override
  Future<void> requestReview() async {
    try {
      if (await launchUrl(_appstore, mode: LaunchMode.externalApplication)) return;
      await launchUrl(_web, mode: LaunchMode.externalApplication);
    } on Object {
      // Not being able to open the listing is not an error.
    }
  }
}
