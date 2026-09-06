part of 'favorites_cubit.dart';

@immutable
abstract class const FavoritesState();

class const FavoritesInitial() extends FavoritesState;

class const FavoritesLoading() extends FavoritesState;

class const FavoritesAdd(final ItemModel story) extends FavoritesState;

class const FavoritesLoaded(final List<ItemModel> stories)
    extends FavoritesState;

class const FavoritesError() extends FavoritesState;

class const FavoritesExportSuccess(final String jsonContent)
    extends FavoritesState;

class const FavoritesImportSuccess(final int count) extends FavoritesState;

class const FavoritesOperationError(final String message)
    extends FavoritesState;
