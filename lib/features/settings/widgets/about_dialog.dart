import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/features/settings/about_providers.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

const String _logoAsset = 'assets/branding/icon.png';

/// Shows the About dialog with the developer links, app logo and version.
Future<void> showAboutAppDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const AboutAppDialog(),
  );
}

class AboutAppDialog extends ConsumerWidget {
  const AboutAppDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final version = ref.watch(appVersionProvider).when(
      data: (value) => value,
      loading: () => null,
      error: (_, _) => null,
    );
    final openLink = ref.watch(linkOpenerProvider);

    void launch(String url) => unawaited(openLink(Uri.parse(url)));

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.aboutTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.aboutDeveloper,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              _AboutLinkTile(
                icon: Icons.code,
                label: l10n.aboutGithubLabel,
                handle: l10n.aboutGithubHandle,
                onTap: () => launch('https://github.com/li-lay'),
              ),
              _AboutLinkTile(
                icon: Icons.send,
                label: l10n.aboutTelegramLabel,
                handle: l10n.aboutTelegramHandle,
                onTap: () => launch('https://t.me/ImLiLay'),
              ),
              _AboutLinkTile(
                icon: Icons.language,
                label: l10n.aboutWebsiteLabel,
                handle: l10n.aboutWebsiteHandle,
                onTap: () => launch('https://lilay.dev'),
              ),
              const SizedBox(height: 16),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(
                    _logoAsset,
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                    semanticLabel: l10n.aboutLogoLabel,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (version != null)
                Text(
                  '${l10n.brandSubtitle} - $version',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.aboutClose),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutLinkTile extends StatelessWidget {
  const _AboutLinkTile({
    required this.icon,
    required this.label,
    required this.handle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String handle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        handle,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(Icons.open_in_new, color: theme.colorScheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
