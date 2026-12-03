// Captures portfolio screenshots of every screen with the real bundled fonts.
//
// Run with `tool/screenshots/capture.sh`; it is not part of `flutter test`.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/router/app_router.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';

const _size = Size(390, 844);
const _pixelRatio = 2.0;

/// Shot name, route, and optional `extra` for routes that take one.
typedef _Shot = (String name, String route, Object? extra);

void main() {
  setUpAll(_loadFonts);

  testWidgets('capture every screen', (tester) async {
    tester.view
      ..physicalSize = _size * _pixelRatio
      ..devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: MaxxApp()));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaxxApp)),
    );
    final router = container.read(appRouterProvider);
    final auth = container.read(authControllerProvider.notifier);
    final theme = container.read(themeControllerProvider.notifier);
    final supplement = demoSeed()['supplement_catalog']!.first;

    Future<void> shoot(_Shot shot) async {
      router.go(shot.$2, extra: shot.$3);
      await _settle(tester);
      // Let real image decoding finish so assets appear in the shot.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await _settle(tester);
      await expectLater(
        find.byType(MaxxApp),
        matchesGoldenFile('../../docs/screenshots/${shot.$1}.png'),
      );
    }

    await theme.toggle(); // Dark is the default; shoot light first.
    for (final shot in const <_Shot>[
      ('02_welcome', '/', null),
      ('03_login', '/login', null),
      ('04_register', '/register', null),
      ('05_otp', '/otp?email=demo@maxx.app&mode=signup', null),
      ('06_forgot_password', '/forgot-password', null),
      ('07_reset_password', '/reset-password', null),
    ]) {
      await shoot(shot);
    }

    // Onboarding screens only show for a new account, so register one.
    await auth.signUp(
      email: 'recruit@maxx.app',
      password: 'Recruit123!',
      fullName: 'New Recruit',
      phone: '',
      dob: '2000-01-01',
    );
    await auth.verifyOtp(
      email: 'recruit@maxx.app',
      token: DemoAccount.otp,
      mode: 'signup',
    );
    for (final shot in const <_Shot>[
      ('08_goals', '/goals', null),
      ('09_weak_spots', '/weakspots?goals=Intermediate', null),
      ('10_stats', '/stats', null),
      // A new account has no plan yet: every card offers the free trial.
      ('11_plans', '/plans', null),
    ]) {
      await shoot(shot);
    }
    await auth.signOut();
    await auth.signIn(DemoAccount.email, DemoAccount.password);

    // Trial states: a GRIND trial with its countdown, a locked SIGMA page,
    // and the checkout a user lands on when the trial is over.
    // Let the sign-in reach the auth controller before editing the profile.
    await _settle(tester);
    final now = DateTime.now().toUtc();
    await auth.updateProfile({
      'role': 'user',
      'plan': 'grind',
      'subscription_status': 'trialing',
      'trial_end': now
          .add(const Duration(days: 4, hours: 13, minutes: 30))
          .toIso8601String(),
    });
    for (final shot in const <_Shot>[
      ('35_trial_home', '/home', null),
      ('36_locked', '/stack-builder', null),
      ('37_plans_trialing', '/plans', null),
      // Debug-only developer tools (trial clock).
      ('39_dev_menu', '/dev', null),
    ]) {
      await shoot(shot);
    }
    await auth.updateProfile({
      'plan': 'alpha',
      'trial_end': now.subtract(const Duration(hours: 1)).toIso8601String(),
    });
    await shoot(('38_trial_ended', '/payment?plan=alpha&expired=1', null));
    await auth.updateProfile({
      'role': 'admin',
      'plan': 'alpha',
      'subscription_status': 'active',
    });

    for (final shot in <_Shot>[
      ('12_payment', '/payment?plan=alpha', null),
      // The top plan: SIGMA unlocks everything, $35 from PlanConfig.
      ('48_payment_sigma', '/payment?plan=sigma', null),
      ('13_home', '/home', null),
      ('14_train', '/train', null),
      (
        '15_exercise',
        '/exercise?id=ex-squat&name=Squat&sets=4&rest=120&xp=40'
            '&youtube=ultWZbUMPL8&swap=Backpack%20squat&swapYoutube=aclHkVaku9U',
        null,
      ),
      ('16_calculator', '/calculator?type=calorie', null),
      ('17_focus', '/focus', null),
      ('18_library', '/library', null),
      ('19_library_book', '/library-book?id=book-1', null),
      ('20_library_video', '/library-video?id=video-1', null),
      ('21_track', '/track', null),
      ('22_profile', '/profile', null),
      ('23_favorites', '/favorites', null),
      ('24_supplements', '/supplements', null),
      ('25_supplement_detail', '/supplement-detail', supplement),
      ('26_stack_builder', '/stack-builder', null),
      ('27_emergency', '/emergency', null),
      ('28_retention', '/retention', null),
      ('29_settings', '/settings', null),
      ('30_edit_profile', '/settings/edit-profile', null),
      ('31_change_password', '/settings/change-password', null),
      ('32_support', '/support', null),
      ('33_admin', '/admin', null),
      ('34_podcast', '/library-video?id=podcast-1', null),
    ]) {
      await shoot(shot);
    }

    await theme.toggle();
    for (final shot in const <_Shot>[
      ('40_home_dark', '/home', null),
      ('41_train_dark', '/train', null),
      ('42_focus_dark', '/focus', null),
      ('43_track_dark', '/track', null),
      ('44_profile_dark', '/profile', null),
      ('45_supplements_dark', '/supplements', null),
      (
        '46_exercise_dark',
        '/exercise?id=ex-squat&name=Squat&sets=4&rest=120&xp=40'
            '&youtube=ultWZbUMPL8&swap=Backpack%20squat&swapYoutube=aclHkVaku9U',
        null,
      ),
      ('47_welcome_dark', '/', null),
    ]) {
      if (shot.$2 == '/') await auth.signOut();
      await shoot(shot);
    }
  });
}

/// Pumps fixed frames: the welcome screen animates forever.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Replaces the test font (Ahem boxes) with the app's real fonts.
Future<void> _loadFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final sdkFonts = '$flutterRoot/bin/cache/artifacts/material_fonts';
  final families = <String, List<String>>{
    'Cinzel': ['assets/fonts/Cinzel.ttf'],
    'Inter': ['assets/fonts/Inter.ttf'],
    'Roboto': [
      '$sdkFonts/Roboto-Regular.ttf',
      '$sdkFonts/Roboto-Medium.ttf',
      '$sdkFonts/Roboto-Bold.ttf',
    ],
    'MaterialIcons': ['$sdkFonts/MaterialIcons-Regular.otf'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}
