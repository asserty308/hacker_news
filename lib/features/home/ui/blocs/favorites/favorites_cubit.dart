import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_core/flutter_core.dart';
import 'package:hacker_news/features/favorites/domain/use_case/export_favorites_use_case.dart';
import 'package:hacker_news/features/favorites/domain/use_case/get_favorites_use_case.dart';
import 'package:hacker_news/features/favorites/domain/use_case/import_favorites_use_case.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';

part 'favorites_state.dart';

class FavoritesCubit({
  required final GetFavoritesUseCase getFavoritesUseCase,
  required final ExportFavoritesUseCase exportFavoritesUseCase,
  required final ImportFavoritesUseCase importFavoritesUseCase,
}) extends Cubit<FavoritesState> {
  this : super(const FavoritesInitial()) {
    loadStories();
  }

  void loadStories() {
    emit(const FavoritesLoading());

    try {
      final stories = getFavoritesUseCase.execute();
      emit(FavoritesLoaded(stories));
    } catch (e) {
      logger.e('FavoritesCubit::loadStories ERROR $e');
      emit(const FavoritesError());
    }
  }

  Future<void> exportFavorites() async {
    try {
      final stories = getFavoritesUseCase.execute();
      if (stories.isEmpty) {
        emit(const FavoritesOperationError('noFavoritesToExport'));
        loadStories();
        return;
      }

      final jsonContent = exportFavoritesUseCase.execute();
      emit(FavoritesExportSuccess(jsonContent));
      loadStories();
    } catch (e) {
      logger.e('FavoritesCubit::exportFavorites ERROR $e');
      emit(const FavoritesOperationError('exportError'));
      loadStories();
    }
  }

  Future<void> importFavorites(String jsonContent) async {
    try {
      final count = await importFavoritesUseCase.execute(jsonContent);
      emit(FavoritesImportSuccess(count));
      loadStories();
    } catch (e) {
      logger.e('FavoritesCubit::importFavorites ERROR $e');
      emit(const FavoritesOperationError('importError'));
      loadStories();
    }
  }
}
