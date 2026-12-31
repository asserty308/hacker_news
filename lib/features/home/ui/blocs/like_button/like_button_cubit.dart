import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_core/flutter_core.dart';
import 'package:hacker_news/features/favorites/data/repositories/favorites_repo.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:material_ui/material_ui.dart';

part 'like_button_state.dart';

class LikeButtonCubit(
  final FavoritesRepository repository,
  final ItemModel story,
) extends Cubit<LikeButtonState> {
  this : super(const LikeButtonState()) {
    synchronize();
  }

  void synchronize() {
    if (isClosed || state.isBusy) return;
    try {
      final favorite = repository.contains(story.id);
      if (favorite != state.isFavorite || state.hasError) {
        emit(LikeButtonState(isFavorite: favorite));
      }
    } catch (error, stackTrace) {
      logger.e('Unable to read favorite', error: error, stackTrace: stackTrace);
      emit(LikeButtonState(isFavorite: state.isFavorite, hasError: true));
    }
  }

  Future<bool> toggle() async {
    if (isClosed || state.isBusy) return false;
    final wasFavorite = state.isFavorite;
    emit(LikeButtonState(isFavorite: wasFavorite, isBusy: true));
    try {
      if (wasFavorite) {
        await repository.removeStory(story.id);
      } else {
        await repository.addStory(story);
      }
      if (!isClosed) emit(LikeButtonState(isFavorite: !wasFavorite));
      return true;
    } catch (error, stackTrace) {
      logger.e(
        'Unable to change favorite',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) {
        emit(LikeButtonState(isFavorite: wasFavorite, hasError: true));
      }
      return false;
    }
  }
}
