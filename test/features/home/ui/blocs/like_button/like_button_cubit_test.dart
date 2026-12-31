import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/features/home/ui/blocs/like_button/like_button_cubit.dart';

import '../../../support/favorites_fixture.dart';
import '../../../support/story_fixtures.dart';

void main() {
  test('toggles, preserves state on failure, and can retry', () async {
    final repo = FakeFavoritesRepository();
    final cubit = LikeButtonCubit(repo, story(1));
    addTearDown(cubit.close);
    expect(await cubit.toggle(), isTrue);
    expect(cubit.state.isFavorite, isTrue);
    repo.failChanges = true;
    expect(await cubit.toggle(), isFalse);
    expect(cubit.state.isFavorite, isTrue);
    expect(cubit.state.hasError, isTrue);
    repo.failChanges = false;
    expect(await cubit.toggle(), isTrue);
    expect(cubit.state.isFavorite, isFalse);
    expect(cubit.state.hasError, isFalse);
  });

  test(
    'ignores repeated taps while saving and synchronizes external changes',
    () async {
      final repo = FakeFavoritesRepository()..pending = Completer<void>();
      final cubit = LikeButtonCubit(repo, story(1));
      addTearDown(cubit.close);
      final operation = cubit.toggle();
      expect(cubit.state.isBusy, isTrue);
      expect(await cubit.toggle(), isFalse);
      repo.pending!.complete();
      expect(await operation, isTrue);
      repo.items.clear();
      cubit.synchronize();
      expect(cubit.state.isFavorite, isFalse);
    },
  );
}
