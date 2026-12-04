import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngx_mobile/features/settings/settings_widgets.dart';

void main() {
  testWidgets('distinguishes selecting the system language from dismissing the dialog', (tester) async {
    final changes = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChoiceTile<String?>(
            title: 'Language',
            value: 'de',
            options: const [(null, 'System language'), ('de', 'Deutsch')],
            onChanged: changes.add,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsOneWidget);
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsNothing);
    expect(changes, isEmpty);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('System language'));
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsNothing);
    expect(changes, <String?>[null]);
  });
}
