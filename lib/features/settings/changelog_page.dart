import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pub_semver/pub_semver.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/states.dart';
import 'about_page.dart';

/// One version section of `CHANGELOG.md` (Keep a Changelog format).
class ChangelogEntry {
  const ChangelogEntry({required this.version, required this.body, this.date});

  /// `1.2.0` or `Unreleased`.
  final String version;
  final DateTime? date;

  /// Markdown below the version heading (`### Added`, bullet lists …).
  final String body;

  bool get isUnreleased => version.toLowerCase() == 'unreleased';
}

/// Splits a Keep-a-Changelog document into its version sections. Bullet
/// continuation lines are joined, link references and empty sections are
/// dropped.
List<ChangelogEntry> parseChangelog(String markdown) {
  final heading = RegExp(r'^##\s+\[?([^\]\s]+)\]?(?:\s+-\s+(\d{4}-\d{2}-\d{2}))?');
  final entries = <ChangelogEntry>[];
  String? version;
  DateTime? date;
  final lines = <String>[];

  void flush() {
    if (version == null) return;
    final body = lines.join('\n').trim();
    if (body.isNotEmpty) entries.add(ChangelogEntry(version: version, date: date, body: body));
    lines.clear();
  }

  for (final raw in markdown.replaceAll('\r', '').split('\n')) {
    final match = heading.firstMatch(raw);
    if (match != null && !raw.startsWith('###')) {
      flush();
      version = match.group(1);
      date = match.group(2) == null ? null : DateTime.tryParse(match.group(2) ?? '');
      continue;
    }
    if (version == null) continue;
    if (RegExp(r'^\[[^\]]+\]:\s').hasMatch(raw)) continue;
    final continuation = RegExp(r'^\s{2,}\S').hasMatch(raw) && !RegExp(r'^\s*[-*]\s').hasMatch(raw);
    if (continuation && lines.isNotEmpty && lines.last.trim().isNotEmpty) {
      lines[lines.length - 1] = '${lines.last.trimRight()} ${raw.trim()}';
    } else {
      lines.add(raw);
    }
  }
  flush();
  return entries;
}

/// The changelog bundled with the app.
final changelogProvider = FutureProvider<List<ChangelogEntry>>(
  (ref) async => parseChangelog(await rootBundle.loadString('CHANGELOG.md')),
);

/// What changed in each version – bundled with the app, works offline.
class ChangelogPage extends ConsumerWidget {
  const ChangelogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final installed = Version.parse(ref.watch(appVersionProvider).split('+').first.split('-').first);
    final entries = ref.watch(changelogProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.changelog)),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(changelogProvider)),
        data: (list) => ListView.builder(
          padding: EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, MediaQuery.paddingOf(context).bottom + 24),
          itemCount: list.length,
          itemBuilder: (context, i) => _EntryCard(entry: list[i], installed: installed),
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.installed});

  final ChangelogEntry entry;
  final Version installed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Version? version;
    try {
      version = Version.parse(entry.version);
    } on FormatException {
      version = null;
    }
    final current = version == installed;
    return Card(
      margin: const EdgeInsets.only(bottom: Insets.md),
      color: current ? scheme.secondaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(Insets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.isUnreleased ? l.changelogUnreleased : l.versionLabel(entry.version),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (current) Chip(label: Text(l.changelogInstalled), visualDensity: VisualDensity.compact),
              ],
            ),
            if (entry.date != null) Text(formatDate(context, entry.date), style: theme.textTheme.bodySmall),
            const SizedBox(height: Insets.sm),
            ChangelogText(markdown: entry.body),
          ],
        ),
      ),
    );
  }
}
