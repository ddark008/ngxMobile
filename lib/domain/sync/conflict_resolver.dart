import 'package:flutter/foundation.dart';

import '../../core/utils/json.dart';
import '../models/custom_field.dart';
import '../models/document.dart';

/// Outcome of merging a local change with the current server state.
sealed class MergeOutcome {
  const MergeOutcome();
}

/// The change can be applied. [patch] contains only the fields that still
/// need to be sent; it is empty when the server already has the same values.
class MergeApply extends MergeOutcome {
  const MergeApply(this.patch);
  final Map<String, Object?> patch;
}

/// At least one field was changed both locally and on the server to different
/// values. The user must decide.
class MergeConflict extends MergeOutcome {
  const MergeConflict({required this.conflicts, required this.mergeablePatch});

  /// Field → (local value, server value).
  final Map<String, (Object?, Object?)> conflicts;

  /// Non-conflicting part of the change, used by [ConflictChoice.merge].
  final Map<String, Object?> mergeablePatch;
}

enum ConflictChoice {
  /// Overwrite the server with all local values.
  keepLocal,

  /// Discard the local change entirely.
  keepServer,

  /// Apply the non-conflicting fields, keep the server for conflicting ones.
  merge,
}

/// Three-way merge of document edits.
///
/// Strategy (documented in `docs/architecture.md`):
///
/// * Every local edit stores the *base* value of each field it touches.
/// * Scalar fields: if the server still has the base value the local value
///   wins; if the server already has the local value nothing is sent; if the
///   server has a third value the field is a conflict. Newer server data is
///   therefore never silently overwritten.
/// * Tags are merged as sets: tags added locally are added, tags removed
///   locally are removed, all other server-side tag changes are kept. Tag
///   edits therefore never conflict.
/// * Custom fields are merged per field the same way as scalar fields: a
///   field changed (or added/removed) locally is applied unless the server
///   changed that same field to a different value.
abstract final class ConflictResolver {
  static MergeOutcome merge({
    required Map<String, Object?> local,
    required Map<String, Object?> base,
    required Map<String, Object?> server,
  }) {
    final patch = <String, Object?>{};
    final conflicts = <String, (Object?, Object?)>{};

    for (final entry in local.entries) {
      final field = entry.key;
      final localValue = entry.value;
      final serverValue = server[field];

      if (field == DocumentField.tags) {
        final merged = mergeTags(
          local: asIntList(localValue).toSet(),
          base: asIntList(base[field]).toSet(),
          server: asIntList(serverValue).toSet(),
        );
        if (!setEquals(merged, asIntList(serverValue).toSet())) {
          patch[field] = merged.toList()..sort();
        }
        continue;
      }

      if (field == DocumentField.customFields) {
        final (merged, conflicting) = mergeCustomFields(
          local: customFieldMap(localValue),
          base: customFieldMap(base[field]),
          server: customFieldMap(serverValue),
        );
        if (conflicting) {
          conflicts[field] = (localValue, serverValue);
        } else if (!valuesEqual(merged, serverValue)) {
          patch[field] = merged;
        }
        continue;
      }

      if (valuesEqual(localValue, serverValue)) continue;
      if (!base.containsKey(field) || valuesEqual(base[field], serverValue)) {
        patch[field] = localValue;
      } else {
        conflicts[field] = (localValue, serverValue);
      }
    }

    if (conflicts.isEmpty) return MergeApply(patch);
    return MergeConflict(conflicts: conflicts, mergeablePatch: patch);
  }

  /// `(server ∪ addedLocally) − removedLocally`
  static Set<int> mergeTags({required Set<int> local, required Set<int> base, required Set<int> server}) {
    final added = local.difference(base);
    final removed = base.difference(local);
    return server.union(added).difference(removed);
  }

  /// Applies the locally changed custom fields to the server's values.
  /// Returns the merged API list and whether a field was changed differently
  /// on both sides.
  static (List<Map<String, Object?>>, bool) mergeCustomFields({
    required Map<int, Object?> local,
    required Map<int, Object?> base,
    required Map<int, Object?> server,
  }) {
    final merged = {...server};
    var conflicting = false;
    for (final id in {...local.keys, ...base.keys}) {
      final inLocal = local.containsKey(id);
      final inBase = base.containsKey(id);
      final inServer = server.containsKey(id);
      final locallyChanged = inLocal != inBase || !customValueEquals(local[id], base[id]);
      if (!locallyChanged) continue;
      final serverUnchanged = inServer == inBase && customValueEquals(server[id], base[id]);
      final sameAsLocal = inServer == inLocal && customValueEquals(server[id], local[id]);
      if (!serverUnchanged && !sameAsLocal) {
        conflicting = true;
        continue;
      }
      if (inLocal) {
        merged[id] = local[id];
      } else {
        merged.remove(id);
      }
    }
    return (customFieldsToJson(merged.entries.map((e) => CustomFieldValue(e.key, e.value))), conflicting);
  }

  /// Resolves a conflict according to the user's [choice]. Returns the patch
  /// to send, or `null` if the local change should be discarded.
  static Map<String, Object?>? resolve(
    ConflictChoice choice, {
    required Map<String, Object?> local,
    required MergeConflict conflict,
  }) => switch (choice) {
    ConflictChoice.keepLocal => {
      ...conflict.mergeablePatch,
      ...{for (final f in conflict.conflicts.keys) f: local[f]},
    },
    ConflictChoice.keepServer => null,
    ConflictChoice.merge => conflict.mergeablePatch.isEmpty ? null : conflict.mergeablePatch,
  };

  /// A delete is safe if the server copy was not modified after the version
  /// the user saw. Otherwise the user has to confirm.
  static bool isDeleteSafe({DateTime? baseModified, DateTime? serverModified}) {
    if (baseModified == null || serverModified == null) return true;
    return !serverModified.isAfter(baseModified);
  }

  static bool valuesEqual(Object? a, Object? b) {
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        final (x, y) = (a[i], b[i]);
        if (x is Map && y is Map) {
          if (!mapEquals(asMap(x).map((k, v) => MapEntry(k, '$v')), asMap(y).map((k, v) => MapEntry(k, '$v')))) {
            return false;
          }
        } else if (!valuesEqual(x, y)) {
          return false;
        }
      }
      return true;
    }
    if (a is String && b is String) return a.trim() == b.trim();
    if (a is num && b is num) return a == b;
    return a == b;
  }
}
