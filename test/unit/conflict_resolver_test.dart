import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/domain/sync/conflict_resolver.dart';

void main() {
  group('ConflictResolver.merge', () {
    test('applies local change when the server still has the base value', () {
      final outcome = ConflictResolver.merge(local: {'title': 'New'}, base: {'title': 'Old'}, server: {'title': 'Old'});
      expect(outcome, isA<MergeApply>());
      expect((outcome as MergeApply).patch, {'title': 'New'});
    });

    test('sends nothing when the server already has the local value', () {
      final outcome = ConflictResolver.merge(local: {'title': 'New'}, base: {'title': 'Old'}, server: {'title': 'New'});
      expect((outcome as MergeApply).patch, isEmpty);
    });

    test('reports a conflict when both sides changed the same field differently', () {
      final outcome = ConflictResolver.merge(
        local: {'title': 'Mine', 'correspondent': 5},
        base: {'title': 'Old', 'correspondent': null},
        server: {'title': 'Theirs', 'correspondent': null},
      );
      expect(outcome, isA<MergeConflict>());
      final conflict = outcome as MergeConflict;
      expect(conflict.conflicts, {'title': ('Mine', 'Theirs')});
      expect(conflict.mergeablePatch, {'correspondent': 5});
    });

    test('never overwrites a newer server value silently', () {
      final outcome = ConflictResolver.merge(
        local: {'document_type': 1},
        base: {'document_type': 2},
        server: {'document_type': 3},
      );
      expect(outcome, isA<MergeConflict>());
    });

    test('merges tags as sets without conflicts', () {
      // Base {1,2}; local removed 2 and added 3; server added 4.
      final outcome = ConflictResolver.merge(
        local: {
          'tags': [1, 3],
        },
        base: {
          'tags': [1, 2],
        },
        server: {
          'tags': [1, 2, 4],
        },
      );
      expect((outcome as MergeApply).patch, {
        'tags': [1, 3, 4],
      });
    });

    test('tag merge is a no-op when the server already matches', () {
      final outcome = ConflictResolver.merge(
        local: {
          'tags': [1, 3],
        },
        base: {
          'tags': [1],
        },
        server: {
          'tags': [3, 1],
        },
      );
      expect((outcome as MergeApply).patch, isEmpty);
    });

    test('treats whitespace-only differences in text as equal', () {
      final outcome = ConflictResolver.merge(
        local: {'title': 'Invoice '},
        base: {'title': 'Old'},
        server: {'title': 'Invoice'},
      );
      expect((outcome as MergeApply).patch, isEmpty);
    });
  });

  group('ConflictResolver.resolve', () {
    final conflict = const MergeConflict(
      conflicts: {'title': ('Mine', 'Theirs')},
      mergeablePatch: {'correspondent': 5},
    );
    final local = {'title': 'Mine', 'correspondent': 5};

    test('keepLocal sends all local values', () {
      expect(ConflictResolver.resolve(ConflictChoice.keepLocal, local: local, conflict: conflict), {
        'correspondent': 5,
        'title': 'Mine',
      });
    });

    test('keepServer discards the change', () {
      expect(ConflictResolver.resolve(ConflictChoice.keepServer, local: local, conflict: conflict), isNull);
    });

    test('merge sends only non-conflicting fields', () {
      expect(ConflictResolver.resolve(ConflictChoice.merge, local: local, conflict: conflict), {'correspondent': 5});
    });
  });

  group('ConflictResolver.isDeleteSafe', () {
    final base = DateTime.utc(2026, 1, 1, 10);
    test('safe when unchanged', () {
      expect(ConflictResolver.isDeleteSafe(baseModified: base, serverModified: base), isTrue);
    });
    test('unsafe when modified on the server afterwards', () {
      expect(
        ConflictResolver.isDeleteSafe(baseModified: base, serverModified: base.add(const Duration(seconds: 1))),
        isFalse,
      );
    });
    test('safe when timestamps are unknown', () {
      expect(ConflictResolver.isDeleteSafe(baseModified: null, serverModified: base), isTrue);
    });
  });

  test('mergeTags', () {
    expect(ConflictResolver.mergeTags(local: {1, 2, 5}, base: {1, 2, 3}, server: {2, 3, 4}), {2, 4, 5});
  });
}
