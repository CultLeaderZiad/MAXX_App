import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';

/// "Continue with Google". In the offline demo it is labelled "(demo)" and
/// signs in with a local demo Google account. The router moves the user on
/// once the session starts (onboarding for a new account, Home otherwise).
class GoogleSignInButton extends ConsumerStatefulWidget {
  const GoogleSignInButton({this.onError, super.key});

  /// Shows a failure. Cancelling the picker is not reported.
  final ValueChanged<String?>? onError;

  @override
  ConsumerState<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<GoogleSignInButton> {
  var _loading = false;

  Future<void> _signIn() async {
    setState(() => _loading = true);
    widget.onError?.call(null);
    final failure = await ref
        .read(authControllerProvider.notifier)
        .signInWithGoogle();
    if (!mounted) return;
    setState(() => _loading = false);
    if (failure != null && failure.code != AuthErrorCode.cancelled) {
      widget.onError?.call(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final google = ref.watch(googleAuthProvider);
    final label = google.isDemo
        ? 'Continue with Google (demo)'
        : 'Continue with Google';
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        height: 52,
        child: OutlinedButton(
          key: const Key('google-sign-in'),
          onPressed: _loading ? null : _signIn,
          style: OutlinedButton.styleFrom(
            backgroundColor: colors.bgSurface,
            foregroundColor: colors.textPrimary,
            side: BorderSide(color: colors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MaxxRadius.md),
            ),
          ),
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _GoogleMark(),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Divider with "or" between the email form and the Google button.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(child: Divider(color: colors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'or',
              style: TextStyle(color: colors.textMuted, fontSize: 12),
            ),
          ),
          Expanded(child: Divider(color: colors.border)),
        ],
      ),
    );
  }
}

/// White disc with a "G" in Google's blue, drawn without a bundled asset.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        shape: BoxShape.circle,
      ),
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontWeight: FontWeight.w800,
          fontSize: 15,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}
