# MAXX Flutter client

Dart rebuild of the Expo app. The TypeScript client stays in `frontend/` until it is removed on purpose.

```bash
flutter pub get
flutter analyze
flutter test
flutter run \
  --dart-define=SUPABASE_URL= \
  --dart-define=SUPABASE_ANON_KEY= \
  --dart-define=BACKEND_URL=
```

See `docs/MIGRATION_PLAN.md` for behavior, env var names, and known gaps. Do not commit key values.
