import 'package:flutter_core/flutter_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hacker_news/core/common/constants.dart';
import 'package:hacker_news/core/di/providers.dart';
import 'package:hacker_news/core/ui/navigation/extensions/navigation_context.dart';
import 'package:hacker_news/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class const SettingsPage({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState() extends AppConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      crossAxisAlignment: .start,
      children: [
        Expanded(child: _scrollView),
        Padding(
          padding: const .symmetric(horizontal: 16.0),
          child: _footer(context),
        ),
      ],
    ),
  );

  Widget get _scrollView => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    restorationId: 'settings_list',
    slivers: [
      SliverAppBar(title: Text(context.l10n.settings), floating: true),
      _body(context),
    ],
  );

  Widget _body(BuildContext context) => SliverList.list(
    children: [
      ListTile(
        title: Text(context.l10n.readingHelp),
        subtitle: Text(context.l10n.readingHelpDescription),
      ),
      _licensesTile(context),
      _showGitHubRepoTile(context),
    ],
  );

  Widget _licensesTile(BuildContext context) => ListTile(
    title: Text(context.l10n.osl),
    onTap: () async {
      final appVersion = await ref.read(appInfoServiceProvider).getAppVersion();
      if (context.mounted) {
        context.pushToLicenses(appVersion);
      }
    },
  );

  Widget _showGitHubRepoTile(BuildContext context) => ListTile(
    title: Text(context.l10n.sourceCode),
    trailing: const Icon(Icons.open_in_new),
    onTap: () async {
      bool opened = false;
      try {
        opened = await launchUrl(Uri.parse(kGitHubRepoUrl));
      } catch (_) {}
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.openStoryFailed)));
      }
    },
  );

  Widget _footer(BuildContext context) => SafeArea(
    child: Padding(padding: const .only(bottom: 8.0), child: _versionText),
  );

  Widget get _versionText => FutureBuilder<String>(
    future: ref.read(appInfoServiceProvider).getAppVersion(),
    builder: (context, snapshot) {
      final version = snapshot.data;
      if (version == null) return const SizedBox.shrink();
      return Text(
        context.l10n.appVersion(version),
        style: context.textTheme.bodySmall,
      );
    },
  );
}
