import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/auth/presentation/google_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _obscure = true;
  var _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final failure = await ref
        .read(authControllerProvider.notifier)
        .signIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (failure == null) return;
    setState(() => _error = failure.message);
    if (failure.code == AuthErrorCode.emailNotVerified) {
      // The repository has sent a fresh code; finish verification.
      final email = Uri.encodeComponent(_email.text.trim());
      await context.push('/otp?email=$email&mode=signup');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return MaxxPage(
      title: 'Welcome Back',
      fallback: '/',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Sign in to continue your journey',
            style: TextStyle(color: colors.textSecondary),
          ),
          const SizedBox(height: 24),
          MaxxField(
            label: 'EMAIL',
            controller: _email,
            hint: 'you@example.com',
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          MaxxField(
            label: 'PASSWORD',
            controller: _password,
            hint: 'Enter password',
            obscure: _obscure,
            onToggleObscure: () => setState(() => _obscure = !_obscure),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push('/forgot-password'),
              child: const Text('Forgot Password?'),
            ),
          ),
          if (_error != null)
            Text(_error!, style: TextStyle(color: colors.red)),
          const SizedBox(height: 12),
          MaxxButton(
            title: 'SIGN IN',
            loading: _loading,
            onPressed: _submit,
          ),
          const AuthOrDivider(),
          GoogleSignInButton(
            onError: (message) => setState(() => _error = message),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.push('/register'),
            child: const Text("Don't have an account? Sign Up"),
          ),
          if (!ref.watch(remoteModeProvider)) ...[
            const SizedBox(height: 24),
            CaptainCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('OFFLINE DEMO'),
                  const SizedBox(height: 4),
                  Text(
                    '${DemoAccount.email} · ${DemoAccount.password}',
                    style: TextStyle(color: colors.textSecondary),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _email.text = DemoAccount.email;
                      _password.text = DemoAccount.password;
                    }),
                    child: const Text('USE DEMO ACCOUNT'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
