import 'package:hacker_news/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

const kSegmentedControlMaxWidth = 320.0;
const kSegmentedControlInset = 4.0;
const kSegmentedControlRadius = 32.0;

class const AnimatedSegmentedButton({
  super.key,
  required final double currentPage,
  required final ValueChanged<int> onPageSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final position = currentPage.clamp(0.0, 1.0);
    final selected = position.round();
    final trackRadius = BorderRadius.circular(kSegmentedControlRadius);
    final segmentRadius = BorderRadius.circular(
      kSegmentedControlRadius - kSegmentedControlInset,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kSegmentedControlMaxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: trackRadius,
        ),
        child: Padding(
          padding: const EdgeInsets.all(kSegmentedControlInset),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: AlignmentDirectional(position * 2 - 1, 0),
                    child: FractionallySizedBox(
                      widthFactor: 0.5,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: segmentRadius,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _segment(
                          context,
                          context.l10n.topStories,
                          0,
                          selected == 0,
                          segmentRadius,
                        ),
                      ),
                      Expanded(
                        child: _segment(
                          context,
                          context.l10n.favorites,
                          1,
                          selected == 1,
                          segmentRadius,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    String label,
    int index,
    bool selected,
    BorderRadius radius,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: () => onPageSelected(index),
        style: TextButton.styleFrom(
          foregroundColor: selected
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
