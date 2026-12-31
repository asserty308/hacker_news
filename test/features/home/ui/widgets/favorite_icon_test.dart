import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/home/ui/widgets/favorite_icon.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('reduced motion displays the correct resting frame immediately', (
    tester,
  ) async {
    Future<void> mount(bool selected) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: FavoriteIcon(isFavorite: selected)),
        ),
      ),
    );
    double? frame() => tester
        .widget<LottieBuilder>(find.byType(LottieBuilder))
        .controller
        ?.value;
    await mount(false);
    expect(frame(), kFavoriteUnselectedFrame);
    await mount(true);
    expect(frame(), kFavoriteSelectedFrame);
    await mount(false);
    expect(frame(), kFavoriteUnselectedFrame);
    await tester.pumpAndSettle();
  });
}
