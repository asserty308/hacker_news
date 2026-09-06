import 'package:hacker_news/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
