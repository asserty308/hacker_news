import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hacker_news/core/ui/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test(
      '$name theme keeps selected and inactive navigation labels readable',
      () {
        final colors = theme.colorScheme;
        expect(
          contrast(colors.onPrimary, colors.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(colors.onPrimaryContainer, colors.primaryContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(colors.onSurfaceVariant, colors.surfaceContainerHigh),
          greaterThanOrEqualTo(4.5),
        );
        expect(colors.primaryContainer, isNot(colors.surfaceContainerHigh));
      },
    );
  }
}
