import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/constants.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../services/update_service.dart';
import '../lock/app_lock_controller.dart';
import 'settings_widgets.dart';
import 'update_controller.dart';

/// Shares a short recommendation with the project link.
Future<void> recommendApp(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final box = context.findRenderObject() as RenderBox?;
  return ref
      .read(appLockProvider.notifier)
      .withoutLocking(
        () => SharePlus.instance.share(
          ShareParams(
            text: l.recommendText(AppConstants.githubUrl),
            subject: l.recommendSubject,
            sharePositionOrigin: box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size,
          ),
        ),
      );
}

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  Future<void> _reportBug(WidgetRef ref) {
    final session = ref.read(sessionProvider);
    // Only non-identifying technical facts – no server URL, no user name.
    final body =
        '''
**Describe the problem**


**Steps to reproduce**
1.

**Environment**
- ngxMobile: ${ref.read(appVersionProvider)}
- Platform: ${defaultTargetPlatform.name} ${Platform.operatingSystemVersion}
- Paperless-ngx: ${session?.profile.serverVersion ?? 'unknown'} (API v${session?.profile.apiVersion ?? '?'})
''';
    final uri = Uri.parse('${AppConstants.githubUrl}/issues/new')
        .replace(queryParameters: {'labels': 'bug', 'body': body});
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final version = ref.watch(appVersionProvider);
    final settings = ref.watch(settingsProvider);

    return SettingsScaffold(
      title: l.aboutApp,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.xs, Insets.sm, Insets.xs, Insets.xl),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: Radii.all(Radii.lg),
                child: Image.asset('assets/images/app_icon.png', width: 64, height: 64),
              ),
              const SizedBox(width: Insets.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppConstants.appName, style: theme.textTheme.headlineSmall),
                    Text(l.versionLabel(version), style: theme.textTheme.bodyMedium),
                    Text(l.appTagline, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: Insets.lg),
          child: _UpdateSection(),
        ),
        SettingsGroup(
          tone: SettingsTone.green,
          children: [
            SwitchListTile(
              secondary: const SettingsIcon(Icons.update),
              title: Text(l.autoUpdateCheck),
              subtitle: Text(l.autoUpdateCheckSubtitle),
              value: settings.autoUpdateCheck,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(autoUpdateCheck: v)),
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.science_outlined),
              title: Text(l.includePrereleases),
              value: settings.includePrereleases,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(includePrereleases: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l.info,
          children: [
            SettingsTile(
              icon: Icons.new_releases_outlined,
              title: l.changelog,
              onTap: () => context.push(Routes.settingsPage('changelog')),
            ),
            Builder(
              builder: (context) => SettingsTile(
                icon: Icons.favorite_outline,
                tone: SettingsTone.pink,
                title: l.recommendApp,
                chevron: false,
                onTap: () => recommendApp(context, ref),
              ),
            ),
            SettingsTile(
              icon: Icons.privacy_tip_outlined,
              tone: SettingsTone.violet,
              title: l.privacy,
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l.privacy),
                  content: SingleChildScrollView(child: Text(l.privacyText)),
                  actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.ok))],
                ),
              ),
            ),
            SettingsTile(
              icon: Icons.gavel_outlined,
              tone: SettingsTone.neutral,
              title: l.licenses,
              value: 'Apache 2.0',
              onTap: () => showLicensePage(
                context: context,
                applicationName: AppConstants.appName,
                applicationVersion: version,
                applicationLegalese: l.legalese,
              ),
            ),
            SettingsTile(
              icon: Icons.code,
              tone: SettingsTone.neutral,
              title: l.sourceCode,
              subtitle: AppConstants.githubUrl,
              onTap: () => _open(AppConstants.githubUrl),
            ),
          ],
        ),
        SettingsGroup(
          title: l.support,
          tone: SettingsTone.orange,
          footer: l.paperlessDisclaimer,
          children: [
            SettingsTile(
              icon: Icons.bug_report_outlined,
              title: l.reportBug,
              subtitle: l.reportBugSubtitle,
              onTap: () => _reportBug(ref),
            ),
            SettingsTile(
              icon: Icons.security_outlined,
              tone: SettingsTone.red,
              title: l.reportVulnerability,
              subtitle: l.reportVulnerabilitySubtitle,
              onTap: () => _open(AppConstants.securityPolicyUrl),
            ),
            SettingsTile(
              icon: Icons.monitor_heart_outlined,
              tone: SettingsTone.teal,
              title: l.diagnostics,
              onTap: () => context.push(Routes.settingsPage('diagnostics')),
            ),
          ],
        ),
      ],
    );
  }
}

class _UpdateSection extends ConsumerWidget {
  const _UpdateSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(updateControllerProvider);
    final result = state.result;
    final latest = result?.latest;

    Widget content;
    if (state.checking) {
      content = Row(
        children: [
          const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: Insets.md),
          Text(l.checkingForUpdates),
        ],
      );
    } else if (state.error != null && result == null) {
      content = Text(l.updateCheckFailed(errorMessage(l, state.error!)), style: TextStyle(color: scheme.error));
    } else if (result == null) {
      content = Text(l.updateNotChecked);
    } else if (!result.updateAvailable || latest == null) {
      content = Row(
        children: [
          Icon(Icons.check_circle_outline, color: scheme.primary),
          const SizedBox(width: Insets.md),
          Expanded(child: Text(l.upToDateVersion(result.current.toString()))),
        ],
      );
    } else {
      content = _ReleaseDetails(release: latest);
    }

    return Container(
      padding: const EdgeInsets.all(Insets.lg),
      decoration: BoxDecoration(
        color: result?.updateAvailable ?? false ? scheme.primaryContainer : settingsCardColor(scheme),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          content,
          const SizedBox(height: Insets.md),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: state.checking ? null : () => ref.read(updateControllerProvider.notifier).check(),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l.checkForUpdates),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReleaseDetails extends StatelessWidget {
  const _ReleaseDetails({required this.release});

  final ReleaseInfo release;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final apk = release.apk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (release.isSecurityRelease)
          Container(
            margin: const EdgeInsets.only(bottom: Insets.md),
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
            decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: Radii.all(Radii.sm)),
            child: Row(
              children: [
                Icon(Icons.shield, size: 18, color: scheme.onErrorContainer),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(l.securityUpdateHint, style: TextStyle(color: scheme.onErrorContainer)),
                ),
              ],
            ),
          ),
        Text(l.updateAvailableVersion(release.version.toString()), style: theme.textTheme.titleMedium),
        if (release.publishedAt != null)
          Text(l.releasedOn(formatDate(context, release.publishedAt)), style: theme.textTheme.bodySmall),
        if (release.prerelease) Text(l.prerelease, style: theme.textTheme.labelSmall),
        const SizedBox(height: Insets.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 260),
          child: SingleChildScrollView(child: ChangelogText(markdown: release.body)),
        ),
        const SizedBox(height: Insets.md),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            if (apk != null && defaultTargetPlatform == TargetPlatform.android)
              FilledButton.icon(
                onPressed: () => launchUrl(Uri.parse(apk.url), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.download),
                label: Text(l.downloadApk),
              ),
            FilledButton.tonalIcon(
              onPressed: () => launchUrl(Uri.parse(release.htmlUrl), mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.open_in_new),
              label: Text(l.viewRelease),
            ),
          ],
        ),
        if (defaultTargetPlatform == TargetPlatform.iOS)
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm),
            child: Text(l.iosUpdateHint, style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}

/// Minimal Markdown rendering for release notes: headings, bullet lists,
/// bold text and inline code. No HTML, no remote images.
class ChangelogText extends StatelessWidget {
  const ChangelogText({super.key, required this.markdown});

  final String markdown;

  static List<InlineSpan> _inline(String text, TextStyle base) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'(\*\*[^*]+\*\*|`[^`]+`|\[[^\]]+\]\([^)]+\))');
    var index = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > index) spans.add(TextSpan(text: text.substring(index, m.start)));
      final token = m.group(0)!;
      if (token.startsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else if (token.startsWith('`')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        );
      } else {
        spans.add(TextSpan(text: token.substring(1, token.indexOf(']'))));
      }
      index = m.end;
    }
    if (index < text.length) spans.add(TextSpan(text: text.substring(index)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium!;
    final children = <Widget>[];
    for (final raw in markdown.replaceAll('\r', '').split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) {
        children.add(const SizedBox(height: Insets.xs));
      } else if (line.startsWith('#')) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm, bottom: 2),
            child: Text(line.replaceFirst(RegExp(r'^#+\s*'), ''), style: theme.textTheme.titleSmall),
          ),
        );
      } else if (RegExp(r'^\s*[-*]\s+').hasMatch(line)) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: Insets.sm, bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: body),
                Expanded(
                  child: Text.rich(
                    TextSpan(style: body, children: _inline(line.replaceFirst(RegExp(r'^\s*[-*]\s+'), ''), body)),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        children.add(Text.rich(TextSpan(style: body, children: _inline(line, body))));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
