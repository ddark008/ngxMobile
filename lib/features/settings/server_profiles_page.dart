import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/api/paperless_api.dart';
import '../../domain/models/server.dart';
import '../../shared/widgets/states.dart';
import '../onboarding/login_page.dart';
import 'profile_switcher.dart';
import 'settings_widgets.dart';
import 'tls_settings.dart';

class ServerProfilesPage extends ConsumerWidget {
  const ServerProfilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final active = ref.watch(sessionProvider)?.profileId;
    return SettingsScaffold(
      title: l.servers,
      bottomPadding: 96,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-server',
        onPressed: () => context.push('${Routes.setup}?add=1'),
        icon: const Icon(Icons.add),
        label: Text(l.addServer),
      ),
      children: [for (final p in profiles) _ProfileCard(profile: p, active: p.id == active)],
    );
  }
}

class _ProfileCard extends ConsumerWidget {
  const _ProfileCard({required this.profile, required this.active});

  final ServerProfile profile;
  final bool active;

  Future<void> _test(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final repo = ref.read(profileRepositoryProvider);
    final token = await repo.token(profile.id);
    final tls = await repo.tls(profile.id);
    if (token == null || !context.mounted) return;
    try {
      final info = await PaperlessApi.probe(profile.baseUrl, token: token, tls: tls);
      await ref.read(profileRepositoryProvider).update(profile.id, info: info);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_outline),
          title: Text(l.connectionOk),
          content: Text(
            l.serverInfoDetails(
              info.serverVersion ?? '?',
              info.apiVersion,
              info.negotiatedApiVersion,
              info.username ?? '?',
            ),
          ),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.ok))],
        ),
      );
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e);
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.removeServerTitle(profile.name),
      message: l.removeServerMessage,
      confirmLabel: l.remove,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!ok) return;
    await ref.read(sessionProvider.notifier).removeProfile(profile);
    if (context.mounted) showSnack(context, l.serverRemoved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final info = [
      if (profile.username != null) l.loggedInAs(profile.username!),
      if (profile.serverVersion != null) 'Paperless-ngx ${profile.serverVersion}',
      if (profile.apiVersion != null) 'API v${profile.apiVersion}',
    ].join(' · ');
    return SettingsGroup(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.md, Insets.sm),
          leading: ProfileAvatar(profile: profile, radius: 24),
          title: Text(
            profile.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(profile.baseUrl, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: active
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
                  decoration: BoxDecoration(color: scheme.primary, borderRadius: Radii.all(Radii.full)),
                  child: Text(l.active, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onPrimary)),
                )
              : FilledButton.tonal(
                  onPressed: () => ref.read(sessionProvider.notifier).activate(profile),
                  child: Text(l.switchTo),
                ),
        ),
        if (info.isNotEmpty)
          ListTile(
            leading: const SettingsIcon(Icons.info_outline, tone: SettingsTone.neutral),
            title: Text(info, style: theme.textTheme.bodyMedium),
          ),
        if (!profile.usesHttps)
          ListTile(
            leading: const SettingsIcon(Icons.warning_amber_rounded, tone: SettingsTone.red),
            title: Text(l.httpWarningShort, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error)),
          ),
        SettingsTile(
          icon: Icons.network_check,
          tone: SettingsTone.green,
          title: l.testConnection,
          chevron: false,
          onTap: () => _test(context, ref),
        ),
        SettingsTile(
          icon: Icons.edit_outlined,
          title: l.edit,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LoginPage(editing: profile))),
        ),
        SettingsTile(
          icon: Icons.verified_user_outlined,
          tone: SettingsTone.violet,
          title: l.certificates,
          onTap: () =>
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TlsSettingsPage(profile: profile))),
        ),
        SettingsTile(
          icon: Icons.delete_outline,
          tone: SettingsTone.red,
          title: l.remove,
          chevron: false,
          onTap: () => _remove(context, ref),
        ),
      ],
    );
  }
}
