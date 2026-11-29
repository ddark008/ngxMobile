import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/sync_models.dart';
import '../../shared/widgets/states.dart';

class UploadQueuePage extends ConsumerWidget {
  const UploadQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final jobs = ref.watch(uploadJobsProvider);
    final session = ref.watch(sessionProvider);
    final hasDone = jobs.value?.any((j) => j.state == UploadState.done) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.uploadQueue),
        actions: [
          if (hasDone) TextButton(onPressed: () => session?.uploads.clearFinished(), child: Text(l.clearFinished)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'queue-upload',
        onPressed: () => context.push(Routes.upload),
        icon: const Icon(Icons.add),
        label: Text(l.upload),
      ),
      body: switch (jobs) {
        AsyncData(:final value) when value.isEmpty => EmptyState(
          icon: Icons.cloud_upload_outlined,
          title: l.uploadQueueEmpty,
          message: l.uploadQueueEmptyMessage,
        ),
        AsyncData(:final value) => ListView.separated(
          padding: EdgeInsets.only(bottom: 96 + MediaQuery.paddingOf(context).bottom),
          itemCount: value.length,
          separatorBuilder: (_, _) => const Divider(indent: 72),
          itemBuilder: (context, i) => _JobTile(job: value[i]),
        ),
        AsyncError(:final error) => ErrorState(error: error),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _JobTile extends ConsumerWidget {
  const _JobTile({required this.job});

  final UploadJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final uploads = ref.watch(sessionProvider)?.uploads;
    final (icon, color, status) = switch (job.state) {
      UploadState.queued => (
        Icons.schedule,
        scheme.onSurfaceVariant,
        job.attempts > 0 ? l.uploadWaitingRetry : l.uploadQueuedState,
      ),
      UploadState.uploading => (
        Icons.cloud_upload_outlined,
        scheme.primary,
        l.uploadUploading((job.progress * 100).round()),
      ),
      UploadState.processing => (Icons.hourglass_top, scheme.primary, l.uploadProcessing),
      UploadState.done => (Icons.check_circle_outline, scheme.primary, l.uploadDone),
      UploadState.failed => (Icons.error_outline, scheme.error, job.error ?? l.uploadFailed),
    };
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(job.metadata.title ?? job.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              status,
              if (job.sizeBytes != null) formatBytes(context, job.sizeBytes!),
              formatRelative(context, job.createdAt),
            ].join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: job.state == UploadState.failed ? scheme.error : null),
          ),
          if (job.state == UploadState.uploading || job.state == UploadState.processing)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: LinearProgressIndicator(value: job.state == UploadState.uploading ? job.progress : null),
            ),
        ],
      ),
      trailing: switch (job.state) {
        UploadState.failed => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l.retry,
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await uploads?.retry(job);
                await uploads?.process();
              },
            ),
            IconButton(tooltip: l.remove, icon: const Icon(Icons.close), onPressed: () => uploads?.remove(job)),
          ],
        ),
        UploadState.queued => IconButton(
          tooltip: l.remove,
          icon: const Icon(Icons.close),
          onPressed: () => uploads?.remove(job),
        ),
        UploadState.done when job.documentId != null => IconButton(
          tooltip: l.openDocument,
          icon: const Icon(Icons.open_in_new),
          onPressed: () => context.push(Routes.document(job.documentId!)),
        ),
        _ => null,
      },
      onTap: job.state == UploadState.done && job.documentId != null
          ? () => context.push(Routes.document(job.documentId!))
          : null,
    );
  }
}
