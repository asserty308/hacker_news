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
  this : super(const LikeButtonInitial()) {
    init();
  }

  void init() {
    emit(const LikeButtonLoading());

    try {
      final isFav = repository.contains(story.id);

      if (isFav) {
        emit(const LikeButtonIsFavorite());
      } else {
        emit(const LikeButtonIsNotFavorite());
      }
    } catch (e) {
      logger.e('Error initializing LikeButtonCubit', error: e);
      if (!isClosed) emit(const LikeButtonError());
    }
  }

  Future<void> add() async {
    try {
      await repository.addStory(story);
      if (!isClosed) emit(const LikeButtonAdded());
    } catch (e) {
      if (!isClosed) emit(const LikeButtonError());
    }
  }

  Future<void> remove() async {
    try {
      await repository.removeStory(story.id);
      if (!isClosed) emit(const LikeButtonRemoved());
    } catch (e) {
      if (!isClosed) emit(const LikeButtonError());
    }
  }
}
