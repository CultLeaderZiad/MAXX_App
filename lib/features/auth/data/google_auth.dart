import 'package:maxx/core/data/demo_seed.dart';

/// A Google account picked by the user, before it is linked to a MAXX
/// account. Remote builds pass [idToken] to the auth backend, which verifies
/// it; the app never trusts the email on its own.
class GoogleAccount {
  const GoogleAccount({
    required this.email,
    required this.displayName,
    this.idToken,
    this.accessToken,
  });

  final String email;
  final String displayName;
  final String? idToken;
  final String? accessToken;
}

/// The Google sign-in step, kept behind an interface so the auth repository
/// does not depend on a plugin.
///
/// - [DemoGoogleAuth]: offline demo. Returns a local demo Google account.
/// - [UnconfiguredGoogleAuth]: remote builds until Google sign-in is wired.
///
/// Real implementation (see `docs/AUTH.md`): add `google_sign_in`, call
/// `GoogleSignIn.instance.authenticate()`, and return the account's
/// `idToken`. The repository then signs in with
/// `FirebaseAuth.signInWithCredential(GoogleAuthProvider.credential(...))`
/// or Supabase `auth.signInWithIdToken(provider: OAuthProvider.google, ...)`.
/// OAuth client IDs come from `--dart-define`; `google-services.json` and
/// `GoogleService-Info.plist` are never committed.
abstract interface class GoogleAuth {
  /// `true` when tapping the button can work in this build.
  bool get isAvailable;

  /// `true` for the offline demo; the button says "(demo)".
  bool get isDemo;

  /// Shows the account picker. Returns `null` when the user cancels.
  Future<GoogleAccount?> pickAccount();

  /// Forgets the picked account so the next sign-in shows the picker again.
  Future<void> signOut();
}

/// Offline stand-in: "picks" the local demo Google account
/// ([DemoAccount.googleEmail]). No network, no keys.
class DemoGoogleAuth implements GoogleAuth {
  const DemoGoogleAuth();

  @override
  bool get isAvailable => true;

  @override
  bool get isDemo => true;

  @override
  Future<GoogleAccount?> pickAccount() async => const GoogleAccount(
    email: DemoAccount.googleEmail,
    displayName: DemoAccount.googleName,
  );

  @override
  Future<void> signOut() async {}
}

/// Used by remote builds until a real [GoogleAuth] is added.
class UnconfiguredGoogleAuth implements GoogleAuth {
  const UnconfiguredGoogleAuth();

  @override
  bool get isAvailable => false;

  @override
  bool get isDemo => false;

  @override
  Future<GoogleAccount?> pickAccount() async => null;

  @override
  Future<void> signOut() async {}
}
