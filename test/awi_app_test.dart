import 'package:flutter_test/flutter_test.dart';
import 'package:awi/src/awi_app.dart';

void main() {
  testWidgets('AWI launches and shows overview', (tester) async {
    await tester.pumpWidget(const AwiApp());
    expect(find.text('Operations overview'), findsOneWidget);
    expect(find.text('DEMO MODE'), findsOneWidget);
  });

  testWidgets('case approval and resolution update status', (tester) async {
    await tester.pumpWidget(const AwiApp());

    await tester.tap(find.text('Cases'));
    await tester.pumpAndSettle();

    // The seeded first case is the only case awaiting approval.
    expect(find.text('Approve'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    // Two cases can be in progress, so target the first action explicitly.
    final resolveAction = find.text('Mark resolved').first;
    expect(find.text('Mark resolved'), findsWidgets);
    await tester.tap(resolveAction);
    await tester.pumpAndSettle();

    // The first case should now show its closed status.
    expect(find.text('Closed'), findsOneWidget);
  });
}
