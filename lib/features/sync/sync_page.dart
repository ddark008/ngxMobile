import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/sync_controller.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/json.dart';
import '../../domain/models/document.dart';
import '../../domain/models/label.dart';
import '../../domain/models/sync_models.dart';
import '../../domain/sync/conflict_resolver.dart';
import '../../shared/widgets/states.dart';

String fieldLabel(AppLocalizations l, String field) => switch (field) {
  DocumentField.title => l.title,
  DocumentField.created => l.created,
  DocumentField.correspondent => l.correspondent,
  DocumentField.documentType => l.documentType,
  DocumentField.storagePath => l.storagePath,
  DocumentField.tags => l.tags,
  DocumentField.archiveSerialNumber => l.asn,
  'modified' => l.modified,
  _ => field,
};

String fieldValue(BuildContext context, LabelStore store, String field, Object? value) {
  final l = context.l10n;
  if (value == null) return l.notAssigned;
  return switch (field) {
    DocumentField.correspondent => store.find(LabelKind.correspondent, asInt(value))?.name ?? '#$value',
    DocumentField.documentType => store.find(LabelKind.documentType, asInt(value))?.name ?? '#$value',
    DocumentField.storagePath => store.find(LabelKind.storagePath, asInt(value))?.name ?? '#$value',
    DocumentField.tags => asIntList(value).map((id) => store.tags[id]?.name ?? '#$id').join(', '),
    DocumentField.created => formatDate(context, asDate(value)),
    'modified' => formatDateTime(context, asDateTime(value)),
    _ => '$value',
  };
}

class SyncPage extends ConsumerWidget {
  const SyncPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = ref.watch(syncControllerProvider);
    final changes = ref.watch(pendingChangesProvider).value ?? const [];
    final offline = ref.watch(isOfflineProvider);
    final settings = ref.watch(settingsProvider);
    final conflicts = changes.where((c) => c.state == PendingChangeState.conflict).toList();
    final failed = changes.where((c) => c.state == PendingChangeState.failed).toList();
    final pending = changes.where((c) => c.state == PendingChangeState.pending).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.synchronization),
        actions: [
          IconButton(
            tooltip: l.syncSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settingsPage('sync')),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Insets.xl),
        children: [
          if (offline) const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.all(Insets.page),
            child: Container(
              padding: const EdgeInsets.all(Insets.lg),
              decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: Radii.all(Radii.lg)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (status.isSyncing)
                        const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3))
                      else
                        Icon(
                          status.lastError != null ? Icons.sync_problem : Icons.cloud_done_outlined,
                          color: status.lastError != null ? scheme.error : scheme.primary,
                        ),
                      const SizedBox(width: Insets.md),
                      Expanded(
                        child: Text(
                          status.isSyncing
                              ? _stepLabel(l, status.progressLabel)
                              : status.lastError != null
                              ? l.syncFailedShort
                              : l.upToDate,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Insets.sm),
                  Text(l.lastSynced(formatRelative(context, status.lastSuccess)), style: theme.textTheme.bodyMedium),
                  if (status.lastError != null)
                    Text(
                      l.lastErrorDetail(status.lastError!),
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
                    ),
                  const SizedBox(height: Insets.xs),
                  Text(
                    settings.autoSync ? l.autoSyncEvery(settings.syncIntervalMinutes) : l.autoSyncOff,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: Insets.lg),
                  Wrap(
                    spacing: Insets.sm,
                    runSpacing: Insets.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: status.isSyncing
                            ? null
                            : () => ref.read(syncControllerProvider.notifier).sync(manual: true),
                        icon: const Icon(Icons.sync),
                        label: Text(l.syncNow),
                      ),
                      OutlinedButton(
                        onPressed: status.isSyncing
                            ? null
                            : () => ref.read(syncControllerProvider.notifier).sync(manual: true, fullReconcile: true),
                        child: Text(l.fullSync),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (changes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.page),
              child: Row(
                children: [
                  Icon(Icons.check, color: scheme.primary),
                  const SizedBox(width: Insets.md),
                  Expanded(child: Text(l.noPendingChanges)),
                ],
              ),
            ),
          if (conflicts.isNotEmpty) ...[
            SectionHeader(title: l.conflicts),
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.page, Insets.sm),
              child: Text(l.conflictsExplanation, style: theme.textTheme.bodySmall),
            ),
            for (final c in conflicts) _ChangeTile(change: c),
          ],
          if (failed.isNotEmpty) ...[
            SectionHeader(title: l.failedChanges),
            for (final c in failed) _ChangeTile(change: c),
          ],
          if (pending.isNotEmpty) ...[
            SectionHeader(title: l.pendingChanges),
            for (final c in pending) _ChangeTile(change: c),
          ],
          SectionHeader(title: l.aboutSync),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.page),
            child: Text(l.syncExplanation, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }

  static String _stepLabel(AppLocalizations l, String? step) {
    final download = RegExp(r'^download:(\d+)/(\d+)$').firstMatch(step ?? '');
    if (download != null) {
      return l.syncStepDownload(int.parse(download.group(1)!), int.parse(download.group(2)!));
    }
    return _fixedStepLabel(l, step);
  }

  static String _fixedStepLabel(AppLocalizations l, String? step) => switch (step) {
    'push' => l.syncStepPush,
    'labels' => l.syncStepLabels,
    'mirror' => l.syncStepMirror,
    'files' => l.syncStepFiles,
    _ => l.syncing,
  };
}

class _ChangeTile extends ConsumerWidget {
  const _ChangeTile({required this.change});

  final PendingChange change;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final store = ref.watch(labelStoreProvider);
    final sync = ref.watch(sessionProvider)?.sync;
    final title = change.documentTitle ?? '#${change.documentId}';
    final description = change.type == PendingChangeType.delete
        ? l.changeDelete
        : change.changes.keys.map((f) => fieldLabel(l, f)).join(', ');

    return ListTile(
      leading: Icon(switch (change.state) {
        PendingChangeState.conflict => Icons.call_split,
        PendingChangeState.failed => Icons.error_outline,
        PendingChangeState.pending =>
          change.type == PendingChangeType.delete ? Icons.delete_outline : Icons.edit_outlined,
      }, color: change.state == PendingChangeState.pending ? null : scheme.error),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          description,
          formatRelative(context, change.createdAt),
          if (change.state == PendingChangeState.failed && change.lastError != null) change.lastError!,
        ].join(' · '),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: change.state == PendingChangeState.conflict
          ? () => _resolve(context, ref, store)
          : () => context.push(Routes.document(change.documentId)),
      trailing: switch (change.state) {
        PendingChangeState.conflict => FilledButton.tonal(
          onPressed: () => _resolve(context, ref, store),
          child: Text(l.resolve),
        ),
        PendingChangeState.failed => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l.retry,
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await sync?.retry(change);
                ref.read(syncControllerProvider.notifier).schedulePush(delay: Duration.zero);
              },
            ),
            IconButton(tooltip: l.discard, icon: const Icon(Icons.undo), onPressed: () => _discard(context, ref)),
          ],
        ),
        PendingChangeState.pending => IconButton(
          tooltip: l.discard,
          icon: const Icon(Icons.undo),
          onPressed: () => _discard(context, ref),
        ),
      },
    );
  }

  Future<void> _discard(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await confirm(context, title: l.discardChange, message: l.discardChangeMessage, confirmLabel: l.discard);
    if (!ok) return;
    await ref.read(sessionProvider)?.sync.discard(change);
  }

  Future<void> _resolve(BuildContext context, WidgetRef ref, LabelStore store) async {
    final choice = await showModalBottomSheet<ConflictChoice>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ConflictSheet(change: change, store: store),
    );
    if (choice == null || !context.mounted) return;
    try {
      await ref.read(sessionProvider)?.sync.resolveConflict(change, choice);
      if (context.mounted) showSnack(context, context.l10n.conflictResolved);
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e);
    }
  }
}

/// Side-by-side comparison of local and server values with the three
/// resolution options.
class ConflictSheet extends StatelessWidget {
  const ConflictSheet({super.key, required this.change, required this.store});

  final PendingChange change;
  final LabelStore store;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final server = change.serverValues ?? const {};
    final isDelete = change.type == PendingChangeType.delete;
    final conflictFields = isDelete ? const <String>[] : server.keys.toList();
    final nonConflicting = change.changes.keys.where((k) => !server.containsKey(k)).toList();

    Widget valueBox(String label, String value, Color bg, Color fg) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(Insets.md),
        decoration: BoxDecoration(color: bg, borderRadius: Radii.all(Radii.md)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelSmall?.copyWith(color: fg)),
            const SizedBox(height: 2),
            Text(value, style: theme.textTheme.bodyMedium?.copyWith(color: fg)),
          ],
        ),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.page, Insets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.resolveConflict, style: theme.textTheme.titleLarge),
            const SizedBox(height: Insets.xs),
            Text(change.documentTitle ?? '#${change.documentId}', style: theme.textTheme.bodyMedium),
            const SizedBox(height: Insets.lg),
            if (isDelete)
              Text(
                l.deleteConflictMessage(fieldValue(context, store, 'modified', server['modified'])),
                style: theme.textTheme.bodyMedium,
              ),
            for (final field in conflictFields) ...[
              Text(fieldLabel(l, field), style: theme.textTheme.titleSmall),
              const SizedBox(height: Insets.sm),
              Row(
                children: [
                  valueBox(
                    l.yourChange,
                    fieldValue(context, store, field, change.changes[field]),
                    scheme.primaryContainer,
                    scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: Insets.sm),
                  valueBox(
                    l.serverVersion,
                    fieldValue(context, store, field, server[field]),
                    scheme.tertiaryContainer,
                    scheme.onTertiaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),
            ],
            if (nonConflicting.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.lg),
                child: Text(
                  l.nonConflictingFields(nonConflicting.map((f) => fieldLabel(l, f)).join(', ')),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.pop(context, ConflictChoice.keepLocal),
              child: Text(isDelete ? l.deleteAnyway : l.keepMine),
            ),
            const SizedBox(height: Insets.sm),
            if (!isDelete && nonConflicting.isNotEmpty) ...[
              FilledButton.tonal(
                onPressed: () => Navigator.pop(context, ConflictChoice.merge),
                child: Text(l.mergeChanges),
              ),
              const SizedBox(height: Insets.sm),
            ],
            OutlinedButton(
              onPressed: () => Navigator.pop(context, ConflictChoice.keepServer),
              child: Text(l.keepServer),
            ),
          ],
        ),
      ),
    );
  }
}
