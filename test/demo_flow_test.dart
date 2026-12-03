import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';

void main() {
  testWidgets('offline demo: sign in with the demo account reaches home', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MaxxApp()));
    await _settle(tester);
    await tester.tap(find.text('I ALREADY HAVE AN ACCOUNT'));
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.text('USE DEMO ACCOUNT'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('OFFLINE DEMO'), findsOneWidget);
    await tester.tap(find.text('USE DEMO ACCOUNT'));
    await tester.pump();
    await tester.ensureVisible(find.text('SIGN IN'));
    await tester.tap(find.text('SIGN IN'));
    await _settle(tester);
    expect(find.text('MISSION CONTROL'), findsOneWidget);
    expect(find.text('Complete a workout'), findsOneWidget);
  });
}

/// The welcome screen animates forever, so pump fixed frames instead of
/// `pumpAndSettle`.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
