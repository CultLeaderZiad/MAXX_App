import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/l10n/l10n.dart';

void main() {
  testWidgets('Arabic copy is right to left', (tester) async {
    await tester.pumpWidget(
      maxxLocalization(
        locale: const Locale('ar'),
        child: Builder(
          builder: (context) => Text(context.l10n?.exploreDemo ?? ''),
        ),
      ),
    );
    expect(find.text('استكشف النسخة التجريبية'), findsOneWidget);
    final direction = Directionality.of(
      tester.element(find.text('استكشف النسخة التجريبية')),
    );
    expect(direction, TextDirection.rtl);
  });
}
