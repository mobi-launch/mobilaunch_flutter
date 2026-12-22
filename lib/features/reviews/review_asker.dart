import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_config.dart';

/// Asks people to review the app.
///
/// Call [requestReview] after something good has happened, such as a finished
/// task. Don't call it from a button, because the stores decide if anything is
/// shown. For a button, use [openStoreListing].
abstract final class ReviewAsker {
  static const _lastAskedKey = 'last_review_request';
  static const _wait = Duration(days: 30);

  /// Asks for a review, unless it has done so in the last 30 days.
  static Future<void> requestReview() async {
    final preferences = SharedPreferencesAsync();
    final lastAsked = DateTime.fromMillisecondsSinceEpoch(
      await preferences.getInt(_lastAskedKey) ?? 0,
    );
    final now = DateTime.now();
    if (now.difference(lastAsked) < _wait) return;

    final review = InAppReview.instance;
    if (!await review.isAvailable()) return;
    await review.requestReview();
    await preferences.setInt(_lastAskedKey, now.millisecondsSinceEpoch);
  }

  /// Opens the page of the app in the store. iOS needs
  /// [AppConfig.appStoreId] for it.
  static Future<void> openStoreListing() =>
      InAppReview.instance.openStoreListing(appStoreId: AppConfig.appStoreId);
}
