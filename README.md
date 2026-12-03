# MAXX

MAXX is a men's self-improvement app built with Flutter and Dart: training (jaw, posture, body), nutrition and supplements, focus and conversation practice, a community feed, and an admin console.

The previous Expo / React Native client and the Python API were retired. They remain in git history at commit `21acb88d75bf3836dd0e6c44b38a98f39cfcc84f`.

## Run

```bash
flutter pub get
flutter run          # offline demo on seeded data, no keys needed
```

Sign in with the demo account `demo@maxx.app` / `MaxxDemo1!` (the sign-in screen can fill it for you). Verification codes in demo mode are `123456`. Demo progress is saved on the device.

To use a live backend instead:

```bash
flutter run --dart-define=USE_REMOTE=true \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=... \
  --dart-define=BACKEND_URL=...
```

Checks: `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`.

See `docs/MIGRATION_PLAN.md` for behavior, the TSX → Dart file map, and known gaps. Do not commit key values.

Developed by Ziad Sabry.
