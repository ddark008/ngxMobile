import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/domain/models/custom_field.dart';
import 'package:ngx_mobile/domain/models/document.dart';
import 'package:ngx_mobile/domain/models/document_filter.dart';
import 'package:ngx_mobile/domain/sync/conflict_resolver.dart';
import 'package:ngx_mobile/features/documents/page_editor_page.dart';

void main() {
  group('CustomField', () {
    test('parses select options with ids (Paperless-ngx ≥ 2.15)', () {
      final f = CustomField.fromJson({
        'id': 2,
        'name': 'Status',
        'data_type': 'select',
        'extra_data': {
          'select_options': [
            {'id': 'a1', 'label': 'Open'},
            {'id': 'b2', 'label': 'Paid'},
          ],
        },
      });
      expect(f.type, CustomFieldType.select);
      expect(f.option('b2')?.label, 'Paid');
      expect(CustomField.decode(f.encode()), f);
    });

    test('parses legacy select options stored by index', () {
      final f = CustomField.fromJson({
        'id': 2,
        'name': 'Status',
        'data_type': 'select',
        'extra_data': {
          'select_options': ['Open', 'Paid'],
        },
      });
      expect(f.option(1)?.label, 'Paid');
      expect(f.selectOptions.first.id, 0);
      expect(CustomField.decode(f.encode()).option(1)?.label, 'Paid');
    });

    test('unknown future data types fall back to text', () {
      expect(CustomField.fromJson({'id': 1, 'name': 'X', 'data_type': 'hologram'}).type, CustomFieldType.string);
    });

    test('monetary values', () {
      expect(MonetaryValue.parse('EUR12.50')?.currency, 'EUR');
      expect(MonetaryValue.parse('EUR12.50')?.amount, 12.5);
      expect(MonetaryValue.parse('99')?.currency, isNull);
      expect(MonetaryValue.parse('-3,5')?.amount, -3.5);
      expect(MonetaryValue.parse('abc'), isNull);
      expect(const MonetaryValue(currency: 'USD', amount: 7).toApi(), 'USD7.00');
      expect(const MonetaryValue(amount: 7.125).toApi(), '7.13');
    });
  });

  group('documents', () {
    final doc = PaperlessDocument.fromJson({
      'id': 1,
      'title': 'Invoice',
      'custom_fields': [
        {'field': 5, 'value': 'EUR1.00'},
        {
          'field': 2,
          'value': [7, 8],
        },
      ],
    });

    test('custom field values are parsed and exposed sorted for editing', () {
      expect(doc.customFields.map((v) => v.fieldId), [5, 2]);
      expect(doc.editableValues()[DocumentField.customFields], [
        {
          'field': 2,
          'value': [7, 8],
        },
        {'field': 5, 'value': 'EUR1.00'},
      ]);
    });

    test('applyFields replaces custom fields', () {
      final updated = doc.applyFields({
        DocumentField.customFields: [
          {'field': 9, 'value': true},
        ],
      });
      expect(updated.customFields, [const CustomFieldValue(9, true)]);
      expect(updated.title, 'Invoice');
    });
  });

  group('DocumentFilter', () {
    const filter = DocumentFilter(
      customFields: [
        CustomFieldCondition(fieldId: 1, op: CustomFieldOp.gte, value: 10),
        CustomFieldCondition(fieldId: 2, op: CustomFieldOp.anyOf, value: ['a', 'b']),
        CustomFieldCondition(fieldId: 3, op: CustomFieldOp.exists),
      ],
    );

    test('builds custom_field_query', () {
      expect(jsonDecode(filter.toQueryParameters()['custom_field_query']!), [
        'AND',
        [
          [1, 'gte', 10],
          [
            2,
            'in',
            ['a', 'b'],
          ],
          [3, 'exists', true],
        ],
      ]);
      expect(filter.activeFilterCount, 3);
      expect(const DocumentFilter().toQueryParameters().containsKey('custom_field_query'), isFalse);
    });

    test('round-trips through JSON (saved searches) and compares by value', () {
      final decoded = DocumentFilter.decode(filter.encode());
      expect(decoded, filter);
      expect(decoded.hashCode, filter.hashCode);
      expect(filter.cleared().customFields, isEmpty);
    });
  });

  group('ConflictResolver with custom fields', () {
    List<Map<String, Object?>> cf(Map<int, Object?> values) =>
        customFieldsToJson(values.entries.map((e) => CustomFieldValue(e.key, e.value)));

    test('applies local field changes on top of other server changes', () {
      final outcome = ConflictResolver.merge(
        local: {
          DocumentField.customFields: cf({1: 'EUR20.00', 2: 'x'}),
        },
        base: {
          DocumentField.customFields: cf({1: 'EUR10.00', 2: 'x', 3: true}),
        },
        server: {
          DocumentField.customFields: cf({1: 'EUR10.00', 2: 'y', 3: true, 4: 'new'}),
        },
      );
      // Field 1 changed locally, 2 changed on the server, 3 removed locally,
      // 4 added on the server.
      expect((outcome as MergeApply).patch[DocumentField.customFields], cf({1: 'EUR20.00', 2: 'y', 4: 'new'}));
    });

    test('the same field changed on both sides is a conflict', () {
      final outcome = ConflictResolver.merge(
        local: {
          DocumentField.customFields: cf({1: 'EUR20.00'}),
        },
        base: {
          DocumentField.customFields: cf({1: 'EUR10.00'}),
        },
        server: {
          DocumentField.customFields: cf({1: 'EUR15.00'}),
        },
      );
      expect(outcome, isA<MergeConflict>());
    });

    test('nothing is sent when the server already has the local values', () {
      final outcome = ConflictResolver.merge(
        local: {
          DocumentField.customFields: cf({
            1: [3, 4],
          }),
        },
        base: {DocumentField.customFields: cf({})},
        server: {
          DocumentField.customFields: cf({
            1: [3, 4],
          }),
        },
      );
      expect((outcome as MergeApply).patch, isEmpty);
    });
  });

  test('split points become Paperless page ranges', () {
    expect(splitRanges({2, 3}, 5), '1-2,3,4-5');
    expect(splitRanges({1}, 2), '1,2');
    expect(splitRanges({4, 9}, 5), '1-4,5');
  });
}
