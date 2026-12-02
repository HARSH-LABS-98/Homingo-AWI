import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:awi/main.dart';

void _phoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1520);
  tester.view.devicePixelRatio = 2.0;
  tester.view.addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('dashboard renders stats and cases from sample data', (tester) async {
    _phoneSurface(tester);
    await tester.pumpWidget(const ProviderScope(child: AwiApp()));
    // Let the simulated 450ms repository latency resolve.
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Operations overview'), findsOneWidget);
    expect(find.text('Open cases'), findsOneWidget);
    expect(find.text('Pending approvals'), findsOneWidget);
    expect(find.text('SAMPLE DATA'), findsOneWidget);
  });

  testWidgets('bottom navigation reaches Cases', (tester) async {
    _phoneSurface(tester);
    await tester.pumpWidget(const ProviderScope(child: AwiApp()));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await tester.tap(find.text('Cases'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Needs approval'), findsWidgets);
  });
}
