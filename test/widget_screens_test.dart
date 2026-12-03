import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/auth/presentation/login_screen.dart';
import 'package:maxx/features/home/presentation/home_screen.dart';

void main() {
  testWidgets('welcome offers the free trial and sign-in', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaxxApp()));
    await tester.pump();
    expect(find.text('START YOUR FREE 7 DAYS'), findsOneWidget);
    expect(find.text('I ALREADY HAVE AN ACCOUNT'), findsOneWidget);
    expect(find.text('Developed by Ziad Sabry'), findsOneWidget);
  });

  testWidgets('login requires both fields before calling Supabase', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: maxxThemeData(MaxxColors.dark),
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.ensureVisible(find.text('SIGN IN'));
    await tester.tap(find.text('SIGN IN'));
    await tester.pump();
    expect(find.text('Please fill in all fields.'), findsOneWidget);
  });

  testWidgets('home shows mission control for a signed-in profile', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWithValue(
            const AuthSnapshot(
              userId: 'user-1',
              email: 'brother@maxx.app',
              configured: true,
              profile: Profile(
                id: 'user-1',
                fullName: 'Ziad',
                onboardingCompleted: true,
                xp: 120,
                plan: 'grind',
              ),
            ),
          ),
        ],
        child: MaterialApp(
          theme: maxxThemeData(MaxxColors.dark),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('MISSION CONTROL'), findsOneWidget);
    expect(find.text('Ziad'), findsOneWidget);
    expect(find.text('Complete a workout'), findsOneWidget);
  });
}
