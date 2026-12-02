import 'package:flutter_test/flutter_test.dart';
import 'package:awi/src/awi_app.dart';

void main() {
  testWidgets('AWI launches and shows overview', (tester) async {
    await tester.pumpWidget(const AwiApp());
    expect(find.text('Operations overview'), findsOneWidget);
    expect(find.text('DEMO MODE'), findsOneWidget);
  });

  testWidgets('case approval changes its status', (tester) async {
    await tester.pumpWidget(const AwiApp());
    await tester.tap(find.text('Cases'));
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('In progress'), findsWidgets);
    expect(find.text('Mark resolved'), findsOneWidget);
  });
}
