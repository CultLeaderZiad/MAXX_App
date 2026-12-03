import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/auth_validation.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/auth/presentation/google_button.dart';
import 'package:maxx/features/onboarding/domain/onboarding_rules.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  var _step = 1;
  var _loading = false;
  String? _error;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController(text: '+20');
  final _height = TextEditingController();
  final _weight = TextEditingController();
  DateTime _dob = DateTime(
    DateTime.now().year - 22,
    DateTime.now().month,
    DateTime.now().day,
  );
  String? _bodyType;
  final _goals = <String>{};
  String? _playType;
  var _terms = false;
  var _obscure = true;
  String? _avatarName;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final error = _validate();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    if (_step < 5) {
      setState(() {
        _step += 1;
        _error = null;
      });
      return;
    }
    if (!_terms) {
      setState(() => _error = 'You must accept the Terms & Privacy Policy');
      return;
    }
    setState(() => _loading = true);
    final dob = DateFormat('yyyy-MM-dd').format(_dob);
    final height = int.tryParse(_height.text);
    final weight = int.tryParse(_weight.text);
    final failure = await ref
        .read(authControllerProvider.notifier)
        .signUp(
          email: _email.text,
          password: _password.text,
          fullName: _name.text,
          phone: _phone.text,
          dob: dob,
          extra: {
            'height_cm': height,
            'weight_kg': weight,
            'body_type': _bodyType,
            'fitness_goals': _goals.toList(),
            'play_type': _playType,
          },
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (failure != null) {
      setState(() => _error = failure.message);
      if (failure.code == AuthErrorCode.emailInUse) {
        await showMaxxAlert(
          context,
          title: 'Account Exists',
          message: 'This email is already registered. Please sign in instead.',
          action: 'Go to Login',
        );
        if (mounted) context.go('/login');
      }
      return;
    }
    final email = Uri.encodeComponent(_email.text.trim());
    await context.push('/otp?email=$email&mode=signup');
  }

  String? _validate() {
    return switch (_step) {
      1 => AuthValidation.signUp(
        email: _email.text,
        password: _password.text,
        fullName: _name.text,
        demo: ref.read(activeDemoPolicyProvider),
      )?.message,
      2 => OnboardingRules.ageError(_dob),
      3 => _bodyType == null ? 'Select your body type' : null,
      4 =>
        _goals.isEmpty
            ? 'Select at least one goal'
            : (_playType == null ? 'Choose your play type' : null),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final strength = PasswordStrength(_password.text);
    return MaxxPage(
      title: switch (_step) {
        1 => 'Create Account',
        2 => 'About You',
        3 => 'Your Body',
        4 => 'Your Goals',
        _ => 'Add Your Photo',
      },
      fallback: '/',
      onBack: () {
        if (_step > 1) {
          setState(() => _step -= 1);
        } else {
          safeBack(context, fallback: '/');
        }
      },
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          GoldProgress(value: _step / 5),
          const SizedBox(height: 20),
          if (_step == 1) ...[
            GoogleSignInButton(
              onError: (message) => setState(() => _error = message),
            ),
            const AuthOrDivider(),
            MaxxField(label: 'FULL NAME', controller: _name),
            const SizedBox(height: 12),
            MaxxField(
              label: 'EMAIL',
              controller: _email,
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            MaxxField(
              label: 'PASSWORD',
              controller: _password,
              obscure: _obscure,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
            ),
            const SizedBox(height: 8),
            if (ref.watch(remoteModeProvider))
              Wrap(
                spacing: 8,
                children: [
                  BadgeChip(label: '8+ chars', active: strength.longEnough),
                  BadgeChip(label: 'Uppercase', active: strength.hasUpper),
                  BadgeChip(label: 'Number', active: strength.hasNumber),
                  BadgeChip(label: 'Symbol', active: strength.hasSymbol),
                ],
              )
            else
              Text(
                'Demo: any password of '
                '${DemoPolicy.standard.minPasswordLength}+ characters works '
                '(for example 123456). New demo accounts are admins.',
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
          ],
          if (_step == 2) ...[
            ListTile(
              title: const Text('DATE OF BIRTH'),
              subtitle: Text(DateFormat('yyyy-MM-dd').format(_dob)),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dob,
                  firstDate: DateTime(DateTime.now().year - 100),
                  lastDate: DateTime(
                    DateTime.now().year - 18,
                    DateTime.now().month,
                    DateTime.now().day,
                  ),
                );
                if (picked != null) setState(() => _dob = picked);
              },
            ),
            MaxxField(
              label: 'PHONE NUMBER (OPTIONAL)',
              controller: _phone,
              keyboard: TextInputType.phone,
              hint: 'Default country code EG (+20)',
            ),
          ],
          if (_step == 3) ...[
            MaxxField(
              label: 'HEIGHT (CM)',
              controller: _height,
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 12),
            MaxxField(
              label: 'WEIGHT (KG)',
              controller: _weight,
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 12),
            for (final type in bodyTypes)
              _SelectTile(
                title: type.label,
                subtitle: type.detail,
                selected: _bodyType == type.key,
                onTap: () => setState(() => _bodyType = type.key),
              ),
          ],
          if (_step == 4) ...[
            const Text(
              "Select all that apply — we'll tailor your experience",
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final goal in fitnessGoals)
                  GestureDetector(
                    onTap: () => setState(() {
                      if (!_goals.add(goal.key)) _goals.remove(goal.key);
                    }),
                    child: BadgeChip(
                      label: goal.label,
                      active: _goals.contains(goal.key),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('CHOOSE YOUR PLAY TYPE'),
            for (final play in playTypes)
              _SelectTile(
                title: play.label,
                subtitle: play.detail,
                selected: _playType == play.key,
                onTap: () => setState(() => _playType = play.key),
              ),
          ],
          if (_step == 5) ...[
            MaxxButton(
              title: _avatarName == null ? 'Choose Photo' : 'Photo selected',
              variant: MaxxButtonVariant.secondary,
              onPressed: () async {
                final file = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 1024,
                  imageQuality: 80,
                );
                if (file != null) setState(() => _avatarName = file.name);
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Photo stays on this device until profile upload. Name ${_name.text}, goals ${_goals.length} selected.',
              style: TextStyle(color: colors.textSecondary),
            ),
            CheckboxListTile(
              value: _terms,
              onChanged: (value) => setState(() => _terms = value ?? false),
              title: const Text(
                'I agree to the Terms of Service and Privacy Policy',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.red)),
          ],
          const SizedBox(height: 16),
          MaxxButton(
            title: _step == 5 ? 'CREATE ACCOUNT' : 'CONTINUE',
            loading: _loading,
            enabled: _step != 5 || _terms,
            onPressed: _next,
          ),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Already have an account? Sign in'),
          ),
        ],
      ),
    );
  }
}

class _SelectTile extends StatelessWidget {
  const _SelectTile({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return ListTile(
      onTap: onTap,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Icon(
        selected ? Icons.check_circle : Icons.circle_outlined,
        color: selected ? colors.gold : colors.textMuted,
      ),
    );
  }
}
