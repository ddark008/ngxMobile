import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

String _locale(BuildContext context) => Localizations.localeOf(context).toLanguageTag();

/// "November 2026"; the year is left out for the current year.
String formatMonth(BuildContext context, DateTime date) {
  final local = date.toLocal();
  final locale = _locale(context);
  return local.year == DateTime.now().year
      ? DateFormat.MMMM(locale).format(local)
      : DateFormat.yMMMM(locale).format(local);
}

String formatDate(BuildContext context, DateTime? date) =>
    date == null ? '—' : DateFormat.yMMMd(_locale(context)).format(date.toLocal());

String formatDateShort(BuildContext context, DateTime? date) =>
    date == null ? '—' : DateFormat.yMd(_locale(context)).format(date.toLocal());

String formatDateTime(BuildContext context, DateTime? date) =>
    date == null ? '—' : DateFormat.yMMMd(_locale(context)).add_Hm().format(date.toLocal());

String formatNumber(BuildContext context, num value) => NumberFormat.decimalPattern(_locale(context)).format(value);

String formatBytes(BuildContext context, int bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final format = NumberFormat(unit == 0 ? '0' : '0.#', _locale(context));
  return '${format.format(value)} ${units[unit]}';
}

/// "just now", "5 min ago", "yesterday", or a date.
String formatRelative(BuildContext context, DateTime? time) {
  if (time == null) return context.l10n.never;
  final l = context.l10n;
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 60) return l.justNow;
  if (diff.inMinutes < 60) return l.minutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l.hoursAgo(diff.inHours);
  if (diff.inDays == 1) return l.yesterday;
  if (diff.inDays < 7) return l.daysAgo(diff.inDays);
  return formatDate(context, time);
}
