import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/onboarding/domain/onboarding_rules.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  String? _selected;
  var _agreed = false;

  Future<void> _continue() async {
    final selected = _selected;
    if (selected == null || !_agreed) return;
    final store = ref.read(keyValueStoreProvider);
    await store.setString('onboarding_goals', selected);
    final userId = ref.read(authControllerProvider).userId;
    if (userId != null) {
      await ref.read(authControllerProvider.notifier).updateProfile({
        'rank': selected,
        'goals': [selected],
      });
    }
    if (mounted) await context.push('/weakspots?goals=$selected');
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'Prime targets?',
      showBack: false,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Select what you want to improve'),
          const SizedBox(height: 16),
          for (final option in goalOptions)
            ListTile(
              title: Text(option.label),
              trailing: Icon(
                _selected == option.key
                    ? Icons.check_circle
                    : Icons.circle_outlined,
              ),
              onTap: () => setState(() => _selected = option.key),
            ),
          CheckboxListTile(
            value: _agreed,
            onChanged: (value) => setState(() => _agreed = value ?? false),
            title: const Text('I agree to Terms and Privacy Policy'),
          ),
          MaxxButton(
            title: 'CONTINUE',
            enabled: _selected != null && _agreed,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}

class WeakSpotsScreen extends ConsumerStatefulWidget {
  const WeakSpotsScreen({required this.goals, super.key});

  final String goals;

  @override
  ConsumerState<WeakSpotsScreen> createState() => _WeakSpotsScreenState();
}

class _WeakSpotsScreenState extends ConsumerState<WeakSpotsScreen> {
  final _selected = <String>{};

  Future<void> _continue() async {
    final values = _selected.toList();
    await ref
        .read(keyValueStoreProvider)
        .setString('onboarding_weak_spots', jsonEncode(values));
    final userId = ref.read(authControllerProvider).userId;
    if (userId != null) {
      await ref.read(authControllerProvider.notifier).updateProfile({
        'weak_spots': values,
      });
    }
    if (mounted) await context.push('/stats');
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: 'Weak spots',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Be honest. This is just between us.'),
          for (final option in weakSpotOptions)
            CheckboxListTile(
              value: _selected.contains(option.key),
              title: Text(option.label),
              onChanged: (checked) => setState(() {
                if (checked ?? false) {
                  _selected.add(option.key);
                } else {
                  _selected.remove(option.key);
                }
              }),
            ),
          MaxxButton(
            title: 'CONTINUE',
            enabled: _selected.isNotEmpty,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  var _heightCm = 178;
  var _weightKg = 75.0;
  var _sleep = 7.0;
  var _activity = 'Moderate';
  var _useMetricHeight = true;
  var _useMetricWeight = true;
  var _loading = false;
  String? _error;

  Future<void> _save() async {
    final heightError = OnboardingRules.heightError(_heightCm);
    final weightError = OnboardingRules.weightError(_weightKg);
    final sleepError = OnboardingRules.sleepError(_sleep);
    final problem = heightError ?? weightError ?? sleepError;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) {
      setState(() => _error = 'Not logged in');
      return;
    }
    final store = ref.read(keyValueStoreProvider);
    final goalsRaw = store.getString('onboarding_goals');
    final weakRaw = store.getString('onboarding_weak_spots') ?? '[]';
    final goals = <String>[];
    if (goalsRaw != null && goalsRaw.isNotEmpty) {
      if (goalsRaw.startsWith('[')) {
        final decoded = jsonDecode(goalsRaw);
        if (decoded is List) {
          goals.addAll([for (final item in decoded) '$item']);
        }
      } else {
        goals.add(goalsRaw);
      }
    }
    final weakDecoded = jsonDecode(weakRaw);
    final weakSpots = weakDecoded is List
        ? [for (final item in weakDecoded) '$item']
        : <String>[];
    setState(() => _loading = true);
    final error = await ref.read(authControllerProvider.notifier).updateProfile(
      {
        'goals': goals,
        'weak_spots': weakSpots,
        'height_cm': _heightCm,
        'weight_kg': _weightKg,
        'sleep_hours': _sleep,
        'activity_level': _activity,
        'onboarding_completed': true,
      },
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      await showMaxxAlert(context, title: 'Save Failed', message: error);
      return;
    }
    await context.push('/plans');
  }

  @override
  Widget build(BuildContext context) {
    final heightLabel = _useMetricHeight
        ? '$_heightCm cm'
        : '${(_heightCm / 2.54 / 12).toStringAsFixed(1)} ft';
    final weightLabel = _useMetricWeight
        ? '${_weightKg.toStringAsFixed(0)} kg'
        : '${(_weightKg * 2.205).toStringAsFixed(0)} lb';
    return MaxxPage(
      title: 'Quick Stats',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('We personalize your program from this.'),
          const SizedBox(height: 12),
          Text('HEIGHT  $heightLabel'),
          Slider.adaptive(
            value: _heightCm.toDouble(),
            min: 140,
            max: 220,
            onChanged: (value) => setState(() => _heightCm = value.round()),
          ),
          TextButton(
            onPressed: () =>
                setState(() => _useMetricHeight = !_useMetricHeight),
            child: Text(_useMetricHeight ? 'cm' : 'ft'),
          ),
          Text('WEIGHT  $weightLabel'),
          Slider.adaptive(
            value: _weightKg,
            min: 40,
            max: 200,
            onChanged: (value) => setState(() => _weightKg = value),
          ),
          TextButton(
            onPressed: () =>
                setState(() => _useMetricWeight = !_useMetricWeight),
            child: Text(_useMetricWeight ? 'kg' : 'lbs'),
          ),
          Text('SLEEP PER NIGHT  ${_sleep.toStringAsFixed(1)} h'),
          Slider.adaptive(
            value: _sleep,
            min: 3,
            max: 12,
            onChanged: (value) => setState(() => _sleep = value),
          ),
          const Text('ACTIVITY LEVEL'),
          Wrap(
            spacing: 8,
            children: [
              for (final level in activityLevels)
                GestureDetector(
                  onTap: () => setState(() => _activity = level),
                  child: BadgeChip(label: level, active: _activity == level),
                ),
            ],
          ),
          if (_error != null) Text(_error!),
          const SizedBox(height: 16),
          MaxxButton(title: 'CONTINUE', loading: _loading, onPressed: _save),
        ],
      ),
    );
  }
}
