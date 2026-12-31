import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_core/flutter_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hacker_news/features/favorites/di/providers.dart';
import 'package:hacker_news/features/home/data/models/item_model.dart';
import 'package:hacker_news/features/home/di/providers.dart';
import 'package:hacker_news/features/home/ui/blocs/favorites/favorites_cubit.dart';
import 'package:hacker_news/features/home/ui/blocs/like_button/like_button_cubit.dart';
import 'package:hacker_news/features/home/ui/widgets/favorite_icon.dart';
import 'package:hacker_news/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class const StoryPageItem({super.key, required final ItemModel story})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<StoryPageItem> createState() => _StoryPageItemState();
}

class _StoryPageItemState() extends AppConsumerState<StoryPageItem> {
  late final LikeButtonCubit _likeButtonCubit;

  @override
  void initState() {
    super.initState();
    _likeButtonCubit = LikeButtonCubit(
      ref.read(favoritesRepoProvider),
      widget.story,
    );
  }

  @override
  void dispose() {
    unawaited(_likeButtonCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<FavoritesCubit, FavoritesState>(
        bloc: ref.watch(favoritesCubitProvider),
        listener: (context, state) {
          if (state is FavoritesLoaded) _likeButtonCubit.synchronize();
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 420;
            final verticalPadding = compact ? 8.0 : 24.0;
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: verticalPadding),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _title(context, compact),
                          if (compact) vGap8 else vGap16,
                          _metadata(context),
                          if (compact) vGap8 else vGap24,
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _favoriteButton(context),
                              if (widget.story.hasExternalUrl)
                                IconButton(
                                  tooltip: context.l10n.openDiscussion,
                                  onPressed: () => _openStory(discussion: true),
                                  icon: const Icon(Icons.chat_bubble_outline),
                                ),
                              IconButton(
                                tooltip: context.l10n.accessibilityShareStory,
                                onPressed: _shareStory,
                                icon: const Icon(Icons.ios_share),
                              ),
                            ],
                          ),
                          BlocBuilder<LikeButtonCubit, LikeButtonState>(
                            bloc: _likeButtonCubit,
                            builder: (context, state) => state.hasError
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Semantics(
                                      liveRegion: true,
                                      child: Text(
                                        context.l10n.favoriteChangeFailed,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                              color: context.colorScheme.error,
                                            ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _title(BuildContext context, bool compact) => Semantics(
    header: true,
    child: Tooltip(
      message: widget.story.hasExternalUrl
          ? context.l10n.readArticle
          : context.l10n.readDiscussion,
      child: TextButton(
        onPressed: _openStory,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: context.colorScheme.onSurface,
        ),
        child: Text(
          widget.story.title,
          textAlign: TextAlign.center,
          style:
              (compact
                      ? context.textTheme.headlineSmall
                      : context.textTheme.headlineMedium)
                  ?.copyWith(fontWeight: FontWeight.w700, height: 1.18),
        ),
      ),
    ),
  );

  Widget _metadata(BuildContext context) {
    final story = widget.story;
    final source = story.urlAuthority.isEmpty
        ? story.discussionUrl.host
        : story.urlAuthority;
    final style = context.textTheme.bodyMedium?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$source · ${story.formattedDifference(context)}',
          style: style,
          textAlign: TextAlign.center,
        ),
        vGap4,
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(context.l10n.storyPoints(story.score), style: style),
            if (story.descendants != null)
              Text(
                context.l10n.storyComments(story.descendants!),
                style: style,
              ),
          ],
        ),
      ],
    );
  }

  Widget _favoriteButton(BuildContext context) =>
      BlocBuilder<LikeButtonCubit, LikeButtonState>(
        bloc: _likeButtonCubit,
        builder: (context, state) => Semantics(
          toggled: state.isFavorite,
          child: IconButton(
            tooltip: state.isFavorite
                ? context.l10n.accessibilityRemoveFromFavorites
                : context.l10n.accessibilityAddToFavorites,
            onPressed: state.isBusy ? null : _toggleFavorite,
            icon: FavoriteIcon(isFavorite: state.isFavorite),
          ),
        ),
      );

  Future<void> _toggleFavorite() async {
    final favorites = ref.read(favoritesCubitProvider);
    if (!await _likeButtonCubit.toggle()) return;
    if (!favorites.isClosed) favorites.loadStories();
  }

  Future<void> _openStory({bool discussion = false}) async {
    final success = await ref
        .read(showStoryUseCaseProvider)
        .execute(widget.story, discussion: discussion);
    if (!success && mounted) _showError(context.l10n.openStoryFailed);
  }

  Future<void> _shareStory() async {
    try {
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          uri: widget.story.realUrl,
          subject: widget.story.title,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (mounted) _showError(context.l10n.shareStoryFailed);
    }
  }

  void _showError(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}
