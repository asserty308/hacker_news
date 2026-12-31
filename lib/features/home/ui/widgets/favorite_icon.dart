import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

// Progress markers in the existing light and dark heart compositions.
const kFavoriteAnimationStart = 0.38;
const kFavoriteSelectedFrame = 0.9;
const kFavoriteUnselectedFrame = 1.0;
const kFavoriteAnimationDuration = Duration(milliseconds: 750);
const kUnfavoriteAnimationDuration = Duration(milliseconds: 250);

class const FavoriteIcon({super.key, required final bool isFavorite})
    extends StatefulWidget {
  @override
  State<FavoriteIcon> createState() => _FavoriteIconState();
}

class _FavoriteIconState()
    extends State<FavoriteIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  double get _restingFrame =>
      widget.isFavorite ? kFavoriteSelectedFrame : kFavoriteUnselectedFrame;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, value: _restingFrame);
  }

  @override
  void didUpdateWidget(covariant FavoriteIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite == widget.isFavorite) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = _restingFrame;
      return;
    }
    _controller.value = widget.isFavorite
        ? kFavoriteAnimationStart
        : kFavoriteSelectedFrame;
    _controller.animateTo(
      _restingFrame,
      duration: widget.isFavorite
          ? kFavoriteAnimationDuration
          : kUnfavoriteAnimationDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = _restingFrame;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: SizedBox.square(
        dimension: 32,
        child: Transform.scale(
          scale: 5,
          child: Lottie.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/favorite_white.json'
                : 'assets/favorite.json',
            controller: _controller,
            renderCache: RenderCache.raster,
          ),
        ),
      ),
    ),
  );
}
