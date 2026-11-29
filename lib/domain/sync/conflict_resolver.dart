import 'package:flutter/foundation.dart';

import '../../core/utils/json.dart';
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
    if (a is List && b is List) return listEquals(a, b);
    if (a is String && b is String) return a.trim() == b.trim();
    if (a is num && b is num) return a == b;
    return a == b;
  }
}
