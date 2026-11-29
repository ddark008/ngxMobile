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
import 'tls_settings.dart';

class ServerProfilesPage extends ConsumerWidget {
  const ServerProfilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final active = ref.watch(sessionProvider)?.profileId;
    return Scaffold(
      appBar: AppBar(title: Text(l.servers)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-server',
        onPressed: () => context.push('${Routes.setup}?add=1'),
        icon: const Icon(Icons.add),
        label: Text(l.addServer),
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: 96 + MediaQuery.paddingOf(context).bottom),
        children: [for (final p in profiles) _ProfileCard(profile: p, active: p.id == active)],
      ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, Insets.sm),
      child: Card(
        color: active ? scheme.secondaryContainer : null,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProfileAvatar(profile: profile, radius: 20),
                  const SizedBox(width: Insets.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.name, style: theme.textTheme.titleMedium),
                        Text(profile.baseUrl, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (active) Chip(label: Text(l.active)),
                ],
              ),
              const SizedBox(height: Insets.md),
              Text(
                [
                  if (profile.username != null) l.loggedInAs(profile.username!),
                  if (profile.serverVersion != null) 'Paperless-ngx ${profile.serverVersion}',
                  if (profile.apiVersion != null) 'API v${profile.apiVersion}',
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
              if (!profile.usesHttps)
                Padding(
                  padding: const EdgeInsets.only(top: Insets.sm),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 16, color: scheme.error),
                      const SizedBox(width: Insets.xs),
                      Expanded(
                        child: Text(
                          l.httpWarningShort,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: Insets.md),
              Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.sm,
                children: [
                  if (!active)
                    FilledButton.tonal(
                      onPressed: () => ref.read(sessionProvider.notifier).activate(profile),
                      child: Text(l.switchTo),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => _test(context, ref),
                    icon: const Icon(Icons.network_check, size: 18),
                    label: Text(l.testConnection),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute<void>(builder: (_) => LoginPage(editing: profile))),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l.edit),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute<void>(builder: (_) => TlsSettingsPage(profile: profile))),
                    icon: const Icon(Icons.verified_user_outlined, size: 18),
                    label: Text(l.certificates),
                  ),
                  TextButton.icon(
                    onPressed: () => _remove(context, ref),
                    icon: Icon(Icons.delete_outline, size: 18, color: scheme.error),
                    label: Text(l.remove, style: TextStyle(color: scheme.error)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
