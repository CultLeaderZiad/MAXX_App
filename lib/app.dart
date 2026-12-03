import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/router/app_router.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';

class MaxxApp extends ConsumerWidget {
  const MaxxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(themeControllerProvider);
    final router = ref.watch(appRouterProvider);
    final colors = choice == ThemeChoice.light
        ? MaxxColors.light
        : MaxxColors.dark;
    ref.listen<String?>(premiumPromptProvider, (previous, next) {
      if (next == null || next.isEmpty) return;
      final host = router.routerDelegate.navigatorKey.currentContext;
      if (host == null) return;
      final dialog = showDialog<void>(
        context: host,
        builder: (context) => AlertDialog(
          backgroundColor: context.maxx.bgSurface,
          title: Text(
            next.contains('ended') ? 'Subscription Expired' : 'Premium',
          ),
          content: Text(next),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                unawaited(router.push('/plans'));
              },
              child: const Text('VIEW PLANS'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Not right now'),
            ),
          ],
        ),
      );
      unawaited(
        dialog.whenComplete(() {
          ref.read(premiumPromptProvider.notifier).clear();
        }),
      );
    });
    return MaterialApp.router(
      title: 'MAXX',
      debugShowCheckedModeBanner: false,
      theme: maxxThemeData(colors),
      routerConfig: router,
    );
  }
}
