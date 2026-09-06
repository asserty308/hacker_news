part of 'like_button_cubit.dart';

@immutable
abstract class const LikeButtonState();

class const LikeButtonInitial() extends LikeButtonState;

class const LikeButtonLoading() extends LikeButtonState;

class const LikeButtonIsFavorite() extends LikeButtonState;

class const LikeButtonIsNotFavorite() extends LikeButtonState;

class const LikeButtonAdded() extends LikeButtonState;

class const LikeButtonRemoved() extends LikeButtonState;

class const LikeButtonError() extends LikeButtonState;
