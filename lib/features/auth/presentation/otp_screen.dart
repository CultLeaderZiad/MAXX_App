import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({required this.email, required this.mode, super.key});

  final String email;
  final String mode;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final List<TextEditingController> _boxes = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());
  var _loading = false;
  var _seconds = 60;
  String? _error;

  Timer? _countdown;

  @override
  void initState() {
    super.initState();
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _seconds <= 0) {
        timer.cancel();
        return;
      }
      setState(() => _seconds -= 1);
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    for (final box in _boxes) {
      box.dispose();
    }
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _code => _boxes.map((box) => box.text).join();

  Future<void> _verify() async {
    if (_code.length < 6) {
      setState(() => _error = 'Please enter the full 6-digit code');
      unawaited(HapticFeedback.vibrate());
      return;
    }
    setState(() => _loading = true);
    final error = await ref
        .read(authControllerProvider.notifier)
        .verifyOtp(email: widget.email, token: _code, mode: widget.mode);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      setState(() => _error = error);
      for (final box in _boxes) {
        box.clear();
      }
      _nodes.first.requestFocus();
      return;
    }
    if (widget.mode == 'recovery') context.go('/reset-password');
  }

  Future<void> _resend() async {
    final error = await ref
        .read(authControllerProvider.notifier)
        .resendOtp(email: widget.email, mode: widget.mode);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    _countdown?.cancel();
    setState(() => _seconds = 60);
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _seconds <= 0) {
        timer.cancel();
        return;
      }
      setState(() => _seconds -= 1);
    });
    await showMaxxAlert(
      context,
      title: 'Code Sent!',
      message: 'Check your email for a new verification code.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final minutes = (_seconds ~/ 60).toString();
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return MaxxPage(
      title: "Verify It's You",
      fallback: '/',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Enter the 6-digit code sent to ${widget.email}',
            style: TextStyle(color: colors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            ref.watch(remoteModeProvider)
                ? 'Check your inbox and spam folder'
                : 'Offline demo: use code ${DemoAccount.otp}',
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 6; i++)
                SizedBox(
                  width: 46,
                  child: TextField(
                    controller: _boxes[i],
                    focusNode: _nodes[i],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: TextStyle(color: colors.textPrimary, fontSize: 20),
                    decoration: const InputDecoration(counterText: ''),
                    onChanged: (value) {
                      if (value.isNotEmpty && i < 5) {
                        _nodes[i + 1].requestFocus();
                      }
                    },
                  ),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.red)),
          ],
          const SizedBox(height: 16),
          TextButton(
            onPressed: _seconds > 0 ? null : _resend,
            child: Text(
              _seconds > 0 ? 'Resend code in $minutes:$seconds' : 'Resend Code',
            ),
          ),
          const SizedBox(height: 12),
          MaxxButton(
            title: 'VERIFY CODE',
            loading: _loading,
            onPressed: _verify,
          ),
        ],
      ),
    );
  }
}
