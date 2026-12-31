import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/home/domain/services/reader_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('remembers a dismissed swipe hint across service instances', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ReaderPreferences();
    expect(await first.hasSeenSwipeHint(), isFalse);
    await first.markSwipeHintSeen();
    expect(await ReaderPreferences().hasSeenSwipeHint(), isTrue);
  });
}
