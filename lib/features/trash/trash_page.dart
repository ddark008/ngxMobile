import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/errors/app_exception.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/document.dart';
import '../../shared/widgets/states.dart';

final trashProvider = FutureProvider.autoDispose<List<PaperlessDocument>>((ref) => requireSession(ref).api.getTrash());

/// Server-side trash (Paperless-ngx ≥ 2.10): restore or delete permanently.
class TrashPage extends ConsumerStatefulWidget {
  const TrashPage({super.key});

  @override
  ConsumerState<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends ConsumerState<TrashPage> {
  final Set<int> _selected = {};

  Future<void> _act(List<int> ids, {required bool restore}) async {
    final l = context.l10n;
    final api = ref.read(sessionProvider)?.api;
    if (api == null || ids.isEmpty) return;
    if (!restore) {
      final ok = await confirm(
        context,
        title: l.deletePermanently,
        message: l.deletePermanentlyMessage(ids.length),
        confirmLabel: l.deletePermanently,
        destructive: true,
      );
      if (!ok) return;
    }
    try {
      restore ? await api.restoreFromTrash(ids) : await api.emptyTrash(ids);
      setState(_selected.clear);
      ref.invalidate(trashProvider);
      if (mounted) showSnack(context, restore ? l.restored(ids.length) : l.deletedPermanently(ids.length));
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final trash = ref.watch(trashProvider);
    final items = trash.value ?? const [];
    final selection = _selected.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(selection ? l.selectedCount(_selected.length) : l.trash),
        actions: [
          if (selection) ...[
            IconButton(
              tooltip: l.restore,
              icon: const Icon(Icons.restore_from_trash_outlined),
              onPressed: () => _act(_selected.toList(), restore: true),
            ),
            IconButton(
              tooltip: l.deletePermanently,
              icon: const Icon(Icons.delete_forever_outlined),
              onPressed: () => _act(_selected.toList(), restore: false),
            ),
          ] else if (items.isNotEmpty)
            TextButton(
              onPressed: () => _act(items.map((d) => d.id).toList(), restore: false),
              child: Text(l.emptyTrash),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(trashProvider),
        child: switch (trash) {
          AsyncData(:final value) when value.isEmpty => ListView(
            children: [
              SizedBox(
                height: 420,
                child: EmptyState(icon: Icons.delete_outline, title: l.trashEmpty, message: l.trashEmptyMessage),
              ),
            ],
          ),
          AsyncData(:final value) => ListView.builder(
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Insets.xl),
            itemCount: value.length,
            itemBuilder: (context, i) {
              final d = value[i];
              return CheckboxListTile(
                value: _selected.contains(d.id),
                onChanged: (v) => setState(() => v! ? _selected.add(d.id) : _selected.remove(d.id)),
                title: Text(d.title),
                subtitle: Text(formatDate(context, d.created)),
                secondary: IconButton(
                  tooltip: l.restore,
                  icon: const Icon(Icons.restore),
                  onPressed: () => _act([d.id], restore: true),
                ),
              );
            },
          ),
          AsyncError(:final error) => ListView(
            children: [
              SizedBox(
                height: 420,
                child: AppException.from(error).kind == AppErrorKind.notFound
                    ? EmptyState(icon: Icons.delete_outline, title: l.trashUnsupported)
                    : ErrorState(error: error, onRetry: () => ref.invalidate(trashProvider)),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
