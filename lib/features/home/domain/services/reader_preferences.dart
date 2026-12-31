import 'package:flutter_core/flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kSwipeHintSeenKey = 'reader.swipeHintSeen';

class ReaderPreferences() {
  Future<bool> hasSeenSwipeHint() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(kSwipeHintSeenKey) ?? false;
    } catch (error, stackTrace) {
      logger.w(
        'Unable to read reader preferences',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<void> markSwipeHintSeen() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(kSwipeHintSeenKey, true);
    } catch (error, stackTrace) {
      logger.w(
        'Unable to persist reader preferences',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
