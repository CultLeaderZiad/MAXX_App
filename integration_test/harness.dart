import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/router/app_router.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';

/// Starts the real app with in-memory demo storage, so each test begins from
/// the seeded offline database.
Future<void> launchApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(overrides: overrides, child: const MaxxApp()),
  );
  await settle(tester);
}

/// Signs in with the seeded demo account through the real login form.
Future<void> signInWithDemo(WidgetTester tester) async {
  await launchApp(tester);
  await tapText(tester, 'I ALREADY HAVE AN ACCOUNT');
  await tapText(tester, 'USE DEMO ACCOUNT');
  expect(find.textContaining('OFFLINE DEMO'), findsOneWidget);
  await tapText(tester, 'SIGN IN');
  expect(find.text('MISSION CONTROL'), findsOneWidget);
}

/// Taps the first widget showing [text], scrolling it into view first.
Future<void> tapText(WidgetTester tester, String text) async {
  var target = find.text(text);
  if (target.evaluate().isEmpty) {
    // Lazy lists only build visible rows; scroll the page until it appears.
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  target = target.first;
  await tester.ensureVisible(target);
  // Let any scroll fling finish so the tap lands where the widget is.
  await settle(tester);
  await tester.tap(target);
  await settle(tester);
}

/// Opens a route directly, for flows that start outside the tab bar.
Future<void> openRoute(WidgetTester tester, String location) async {
  ProviderScope.containerOf(
    tester.element(find.byType(MaxxApp)),
  ).read(appRouterProvider).go(location);
  await settle(tester);
}

/// The welcome screen animates forever, so pump fixed frames instead of
/// `pumpAndSettle`.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Types into the [index]th text field on screen. Scrolls the page back to
/// the top first when the field is not built (lazy lists drop rows that
/// scrolled away).
Future<void> typeInto(WidgetTester tester, int index, String text) async {
  final fields = find.byType(EditableText);
  if (fields.evaluate().length <= index) {
    final page = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    if (page.evaluate().isNotEmpty) {
      await tester.drag(page.first, const Offset(0, 3000));
      await settle(tester);
    }
  }
  await tester.enterText(fields.at(index), text);
  await tester.pump();
}

/// Types into the `MaxxField` labelled [label], scrolling it into view.
Future<void> typeIntoField(
  WidgetTester tester,
  String label,
  String text,
) async {
  final labelFinder = find.text(label);
  if (labelFinder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      labelFinder,
      -200,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  final field = find.descendant(
    of: find.ancestor(of: labelFinder, matching: find.byType(MaxxField)),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await settle(tester);
  await tester.enterText(field, text);
  await tester.pump();
}
