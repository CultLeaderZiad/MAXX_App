/// Rules that apply to the **offline demo only**. They make the demo easy to
/// test and show; they never apply to a remote backend (Supabase/Firebase),
/// which keeps strict validation and never grants admin on sign-up.
///
/// This is the one place to change them. Tests can pass their own policy
/// through `demoPolicyProvider`, and a build can switch admin sign-up off with
/// `--dart-define=DEMO_ADMIN_SIGNUP=false` to try the trial and plan locks
/// with a fresh account.
class DemoPolicy {
  const DemoPolicy({
    this.adminOnSignUp = true,
    this.minPasswordLength = 6,
  });

  /// The policy the demo build uses.
  static const standard = DemoPolicy();

  /// Demo accounts (email sign-up and Google demo) are created as admins on
  /// the top plan's feature set: every screen is open, the admin console is
  /// visible and no trial or plan gate applies.
  final bool adminOnSignUp;

  /// Shortest password the demo accepts (so `123456` works). Remote builds
  /// use `AuthValidation.minPasswordLength` plus the letter and digit rule.
  final int minPasswordLength;
}
