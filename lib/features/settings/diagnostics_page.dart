import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/sync_controller.dart';
import '../../core/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/states.dart';
import 'settings_widgets.dart';

/// Technical information for bug reports. Everything shown here stays on
/// the device unless the user copies it; logs are redacted (no tokens).
class DiagnosticsPage extends ConsumerStatefulWidget {
  const DiagnosticsPage({super.key});

  @override
  ConsumerState<DiagnosticsPage> createState() => _DiagnosticsPageState();
}

class _DiagnosticsPageState extends ConsumerState<DiagnosticsPage> {
  String _report() {
    final session = ref.read(sessionProvider);
    final sync = ref.read(syncControllerProvider);
    final buffer = StringBuffer()
      ..writeln('ngxMobile ${ref.read(appVersionProvider)}')
      ..writeln('Platform: ${defaultTargetPlatform.name} ${Platform.operatingSystemVersion}')
      ..writeln('Dart: ${Platform.version.split(' ').first}')
      ..writeln('Paperless-ngx: ${session?.profile.serverVersion ?? '-'} (API v${session?.profile.apiVersion ?? '-'})')
      ..writeln('HTTPS: ${session?.profile.usesHttps ?? '-'}')
      ..writeln('Pending: ${sync.pendingCount}, conflicts: ${sync.conflictCount}, failed: ${sync.failedCount}')
      ..writeln('Last sync: ${sync.lastSuccess?.toIso8601String() ?? '-'} ${sync.lastError ?? ''}')
      ..writeln()
      ..writeln('--- Log ---');
    for (final r in AppLogger.records) {
      buffer.writeln(r);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final records = AppLogger.records.reversed.toList();
    final theme = Theme.of(context);
    return SettingsScaffold(
      title: l.diagnostics,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.xs, 0, Insets.xs, Insets.lg),
          child: Text(l.diagnosticsExplanation, style: theme.textTheme.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.xs, 0, Insets.xs, Insets.lg),
          child: Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _report()));
                  showSnack(context, l.copied);
                },
                icon: const Icon(Icons.copy),
                label: Text(l.copyReport),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(AppLogger.clear),
                icon: const Icon(Icons.delete_sweep_outlined),
                label: Text(l.clearLog),
              ),
            ],
          ),
        ),
        SettingsGroup(
          title: l.logEntries(records.length),
          children: [
            if (records.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(Insets.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final r in records)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          '${r.time.toIso8601String().substring(11, 19)} ${r.level.name.toUpperCase()} [${r.tag}] ${r.message}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: switch (r.level) {
                              LogLevel.error => theme.colorScheme.error,
                              LogLevel.warning => theme.colorScheme.tertiary,
                              _ => null,
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
