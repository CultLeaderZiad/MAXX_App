import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/onboarding/domain/onboarding_rules.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  var _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your email');
      return;
    }
    setState(() => _loading = true);
    final error = await ref
        .read(authControllerProvider.notifier)
        .sendReset(_email.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final email = Uri.encodeComponent(_email.text.trim());
    await context.push('/otp?email=$email&mode=recovery');
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'Reset Password',
      fallback: '/',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            Env.useRemote
                ? 'Enter your email to receive a password reset code.'
                : 'Demo mode: use demo@maxx.app, then any 6-digit code.',
          ),
          const SizedBox(height: 20),
          MaxxField(
            label: 'EMAIL ADDRESS',
            controller: _email,
            hint: 'you@example.com',
            keyboard: TextInputType.emailAddress,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!),
          ],
          const SizedBox(height: 20),
          MaxxButton(
            title: 'SEND RESET CODE',
            loading: _loading,
            onPressed: _send,
          ),
        ],
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _obscure = true;
  var _loading = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_password.text.isEmpty || _confirm.text.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    final rule = OnboardingRules.passwordError(_password.text);
    if (rule != null) {
      setState(() => _error = rule);
      return;
    }
    setState(() => _loading = true);
    final error = await ref
        .read(authControllerProvider.notifier)
        .updatePassword(_password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    await showMaxxAlert(
      context,
      title: 'Password Updated',
      message: 'Your password has been successfully reset. Please sign in with your new password.',
      action: 'Go to Login',
    );
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'New Password',
      showBack: false,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Please enter your new password.'),
          const SizedBox(height: 20),
          MaxxField(
            label: 'NEW PASSWORD',
            controller: _password,
            hint: 'Min 8 chars',
            obscure: _obscure,
            onToggleObscure: () => setState(() => _obscure = !_obscure),
          ),
          const SizedBox(height: 16),
          MaxxField(
            label: 'CONFIRM NEW PASSWORD',
            controller: _confirm,
            hint: 'Confirm password',
            obscure: _obscure,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!),
          ],
          const SizedBox(height: 20),
          MaxxButton(
            title: 'UPDATE PASSWORD',
            loading: _loading,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
