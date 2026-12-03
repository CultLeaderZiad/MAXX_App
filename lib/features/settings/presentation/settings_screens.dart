import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/home/domain/progress.dart';
import 'package:maxx/features/onboarding/domain/onboarding_rules.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(authControllerProvider).profile;
    final theme = ref.watch(themeControllerProvider);
    final created = DateTime.tryParse(profile?.createdAt ?? '');
    final end = DateTime.tryParse(profile?.trialEnd ?? '');
    final days = trialDaysLeft(trialEnd: end, createdAt: created);
    return MaxxPage(
      title: 'Settings',
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TrialBanner(daysLeft: days, plan: profile?.plan ?? 'trial'),
          ),
          const ListTile(title: Text('ACCOUNT')),
          if (profile?.isAdmin ?? false)
            ListTile(
              title: const Text('Admin dashboard'),
              onTap: () => context.push('/admin'),
            ),
          ListTile(
            title: const Text('Edit Profile'),
            onTap: () => context.push('/settings/edit-profile'),
          ),
          ListTile(
            title: const Text('Change Password'),
            onTap: () => context.push('/settings/change-password'),
          ),
          ListTile(
            title: const Text('Delete Account'),
            subtitle: const Text(
              'Signs you out. The server has no delete endpoint.',
            ),
            onTap: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/');
            },
          ),
          const ListTile(title: Text('SECURITY')),
          ListTile(
            title: const Text('Face ID'),
            subtitle: const Text(
              'The Expo build only showed an alert. Biometrics are not enrolled.',
            ),
            onTap: () => showMaxxAlert(
              context,
              title: 'Face ID',
              message: 'Biometric unlock is not wired in this version.',
            ),
          ),
          const ListTile(title: Text('APPEARANCE')),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: theme == ThemeChoice.dark,
            onChanged: (_) =>
                ref.read(themeControllerProvider.notifier).toggle(),
          ),
          ListTile(
            title: const Text('AI Engine'),
            onTap: () => context.go('/focus'),
          ),
          const ListTile(title: Text('SUBSCRIPTION')),
          ListTile(
            title: Text(
              'Current plan ${(profile?.plan ?? 'trial').toUpperCase()}',
            ),
            onTap: () => context.push('/plans'),
          ),
          ListTile(
            title: const Text('Cancel'),
            onTap: () => showMaxxAlert(
              context,
              title: 'Cancel',
              message: 'Billing is a mock checkout. There is no live subscription to cancel.',
            ),
          ),
          const ListTile(title: Text('SUPPORT')),
          ListTile(
            title: const Text('Support'),
            onTap: () => context.push('/support'),
          ),
          ListTile(
            title: const Text('Supplements'),
            onTap: () => context.push('/supplements'),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: MaxxButton(
              title: 'SIGN OUT',
              variant: MaxxButtonVariant.danger,
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) context.go('/');
              },
            ),
          ),
          const ListTile(title: Text('MAXX 1.0.0 · Flutter rebuild')),
        ],
      ),
    );
  }
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _bio;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(authControllerProvider).profile;
    _name = TextEditingController(text: profile?.fullName ?? '');
    _username = TextEditingController(text: profile?.username ?? '');
    _bio = TextEditingController(text: profile?.bio ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'Edit Profile',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxxField(label: 'FULL NAME', controller: _name),
          const SizedBox(height: 12),
          MaxxField(label: 'USERNAME', controller: _username),
          const SizedBox(height: 12),
          MaxxField(
            label: 'BIO',
            controller: _bio,
            maxLength: 200,
            maxLines: 4,
          ),
          Text('${_bio.text.length}/200'),
          const SizedBox(height: 12),
          MaxxButton(
            title: 'SAVE',
            loading: _saving,
            onPressed: () async {
              setState(() => _saving = true);
              final error = await ref
                  .read(authControllerProvider.notifier)
                  .updateProfile({
                    'full_name': _name.text.trim(),
                    'username': _username.text.trim(),
                    'bio': _bio.text,
                    'updated_at': DateTime.now().toIso8601String(),
                  });
              if (!context.mounted) return;
              setState(() => _saving = false);
              if (error != null) {
                await showMaxxAlert(
                  context,
                  title: 'Save failed',
                  message: error,
                );
                return;
              }
              safeBack(context);
            },
          ),
        ],
      ),
    );
  }
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _old = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _old.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'Change Password',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxxField(label: 'CURRENT PASSWORD', controller: _old, obscure: true),
          const SizedBox(height: 12),
          MaxxField(label: 'NEW PASSWORD', controller: _next, obscure: true),
          const SizedBox(height: 12),
          MaxxField(label: 'CONFIRM', controller: _confirm, obscure: true),
          if (_error != null) Text(_error!),
          const SizedBox(height: 12),
          MaxxButton(
            title: 'UPDATE',
            onPressed: () async {
              if (_old.text.isEmpty ||
                  _next.text.isEmpty ||
                  _confirm.text.isEmpty) {
                setState(() => _error = 'Please fill in all fields.');
                return;
              }
              if (_next.text != _confirm.text) {
                setState(() => _error = 'Passwords do not match.');
                return;
              }
              final rule = OnboardingRules.passwordError(_next.text);
              if (rule != null) {
                setState(() => _error = rule);
                return;
              }
              final error = await ref
                  .read(authControllerProvider.notifier)
                  .updatePassword(_next.text);
              if (!context.mounted) return;
              if (error != null) {
                setState(() => _error = error);
                return;
              }
              safeBack(context);
            },
          ),
          const Text(
            'The current password is collected to match the Expo form. Supabase updateUser does not verify the old password.',
          ),
        ],
      ),
    );
  }
}

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  var _category = 'Bug';
  final _subject = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'SUPPORT',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('ZIAD SABRY'),
          TextButton(
            onPressed: () => launchUrl(Uri.parse('https://wa.me/201557242579')),
            child: const Text('WhatsApp'),
          ),
          TextButton(
            onPressed: () => launchUrl(Uri.parse('mailto:ziad@softcode.cloud')),
            child: const Text('Email'),
          ),
          DropdownButton<String>(
            value: _category,
            items: const [
              DropdownMenuItem(value: 'Billing', child: Text('Billing')),
              DropdownMenuItem(value: 'Bug', child: Text('Bug')),
              DropdownMenuItem(value: 'Feature', child: Text('Feature')),
              DropdownMenuItem(value: 'Account', child: Text('Account')),
              DropdownMenuItem(value: 'AI', child: Text('AI')),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (value) =>
                setState(() => _category = value ?? _category),
          ),
          MaxxField(label: 'SUBJECT', controller: _subject),
          const SizedBox(height: 8),
          MaxxField(label: 'MESSAGE', controller: _message, maxLines: 4),
          const SizedBox(height: 8),
          MaxxButton(
            title: 'SEND TRANSMISSION',
            onPressed: () async {
              if (_subject.text.trim().isEmpty ||
                  _message.text.trim().isEmpty) {
                await showMaxxAlert(
                  context,
                  title: 'Missing',
                  message: 'Subject and message are required.',
                );
                return;
              }
              final profile = ref.read(authControllerProvider).profile;
              await ref.read(contentRepositoryProvider).supportTicket({
                'name': profile?.fullName ?? 'Brother',
                'email': ref.read(authControllerProvider).email ?? '',
                'category': _category,
                'subject': _subject.text.trim(),
                'message': _message.text.trim(),
              });
              if (!context.mounted) return;
              await showMaxxAlert(
                context,
                title: 'Transmission Sent',
                message: 'Support has the message.',
              );
            },
          ),
          const SizedBox(height: 16),
          const Text('TACTICAL KNOWLEDGE BASE'),
          for (final faq in supportFaqs)
            ExpansionTile(
              title: Text(faq.label),
              children: [Text(faq.detail ?? '')],
            ),
        ],
      ),
    );
  }
}
