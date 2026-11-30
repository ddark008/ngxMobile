import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngx_mobile/domain/models/app_settings.dart';
import 'package:ngx_mobile/domain/models/custom_field.dart';
import 'package:ngx_mobile/features/documents/filter_bar.dart';

import '../helpers/app_harness.dart';
import '../helpers/fixtures.dart';

void main() {
  const settings = AppSettings(dynamicColor: false, autoSync: false, startPage: StartPage.documents);

  Future<(AppHarness, CustomFieldSample)> start(WidgetTester tester) async {
    final app = AppHarness(tester);
    final cf = CustomFieldSample(app.mock, app.data);
    await app.start(settings: settings);
    return (app, cf);
  }

  testWidgets('detail page shows formatted custom field values and document links', (tester) async {
    final (app, _) = await start(tester);
    await app.tap(find.text('Car insurance 2027'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await app.settle();
    expect(find.text('Amount'), findsOneWidget);
    expect(find.text('€412.60'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget, reason: 'select option label');
    expect(find.text('NI-2027-554'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Electricity bill October'), findsOneWidget);

    await app.tap(find.widgetWithText(ActionChip, 'Electricity bill October'));
    expect(find.text('City Utilities'), findsWidgets, reason: 'linked document opened');
  });

  testWidgets('custom fields are edited, added and removed', (tester) async {
    final (app, cf) = await start(tester);
    await app.tap(find.text('Electricity bill October'));
    await app.tap(find.widgetWithText(FilledButton, 'Edit'));
    expect(find.text('Edit document'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Add field'),
      300,
      scrollable: find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first,
    );
    await app.settle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '99,50');
    await app.tap(find.byTooltip('Remove Paid'));
    await app.tap(find.text('Add field'));
    await app.tap(find.text('Contract no'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Contract no'), 'CU-77');
    await app.tap(find.text('Save'));
    await app.settle(20);

    expect(customFieldMap(app.mock.documents[app.data.electricity]!['custom_fields']), {
      cf.amount: 'EUR99.50',
      cf.status: 'opt-open',
      cf.due: '2026-12-01',
      cf.contract: 'CU-77',
    });
  });

  testWidgets('filter chip builds a custom_field_query', (tester) async {
    final (app, cf) = await start(tester);
    // The chip is the last one of the horizontally scrolling filter bar
    // (very wide with the test font): scroll to the end.
    final bar = find.descendant(of: find.byType(FilterBar), matching: find.byType(Scrollable));
    await tester.scrollUntilVisible(find.widgetWithText(FilterChip, 'Fields'), 300, scrollable: bar);
    await tester.drag(bar, const Offset(-600, 0));
    await app.settle();
    await app.tap(find.widgetWithText(FilterChip, 'Fields'));
    await app.tap(find.text('Add condition'));
    await app.tap(find.text('Amount'));
    await tester.enterText(find.widgetWithText(TextField, 'From'), '100');
    await app.tap(find.text('Add'));
    expect(find.text('Amount ≥ 100'), findsOneWidget);
    await app.tap(find.text('Apply'));

    expect(find.text('1 document'), findsOneWidget);
    expect(find.text('Car insurance 2027'), findsOneWidget);
    expect(jsonDecode(app.mock.requests.last.query['custom_field_query']!), [
      'AND',
      [
        [cf.amount, 'gte', 100],
      ],
    ]);
  });
}
