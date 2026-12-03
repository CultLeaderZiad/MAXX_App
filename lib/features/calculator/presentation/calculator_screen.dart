import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/calculator/domain/body_math.dart';
import 'package:maxx/features/content/data/content_repository.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({required this.type, super.key});

  final String type;

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final _weight = TextEditingController(text: '75');
  final _height = TextEditingController(text: '178');
  final _age = TextEditingController(text: '22');
  final _bodyFat = TextEditingController(text: '15');
  final _waist = TextEditingController();
  final _neck = TextEditingController();
  final _calories = TextEditingController(text: '2500');
  var _male = true;
  var _imperial = false;
  var _activity = 'moderate';
  var _goal = 'recomp';
  var _climate = 'Normal';
  var _sleepGoal = 'standard';
  final _wakeHour = TextEditingController(text: '7');
  final _wakeMinute = TextEditingController(text: '00');
  var _wakePm = false;
  String? _summary;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(authControllerProvider).profile;
    if (profile?.weightKg != null) {
      _weight.text = profile!.weightKg!.round().toString();
    }
    if (profile?.heightCm != null) {
      _height.text = profile!.heightCm!.toString();
    }
    if (profile?.age != null) _age.text = profile!.age!.toString();
    if (profile?.gender == 'female') _male = false;
    Future<void>.microtask(_prefill);
  }

  Future<void> _prefill() async {
    final userId = ref.read(authControllerProvider).userId;
    if (userId == null) return;
    final rows = await ref
        .read(contentRepositoryProvider)
        .calculatorResults(userId);
    for (final row in rows) {
      if (readString(row, 'calc_type') != widget.type) continue;
      final inputs = asJsonMap(row['inputs']);
      if (inputs == null) return;
      setState(() {
        final activity = readString(inputs, 'activity_level');
        final goal = readString(inputs, 'goal');
        if (activity.isNotEmpty) _activity = activity;
        if (goal.isNotEmpty) _goal = goal;
        final calories = readString(inputs, 'calories_target');
        if (calories.isNotEmpty) _calories.text = calories;
        final neck = readString(inputs, 'neck_cm');
        final waist = readString(inputs, 'waist_cm');
        if (neck.isNotEmpty) _neck.text = neck;
        if (waist.isNotEmpty) _waist.text = waist;
      });
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _weight,
      _height,
      _age,
      _bodyFat,
      _waist,
      _neck,
      _calories,
      _wakeHour,
      _wakeMinute,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double get _kg =>
      BodyMath.toKg(double.tryParse(_weight.text) ?? 0, imperial: _imperial);
  double get _cm =>
      BodyMath.toCm(double.tryParse(_height.text) ?? 0, imperial: _imperial);

  Future<void> _save(Map<String, Object?> results) async {
    final profile = ref.read(authControllerProvider).profile;
    final userId = profile?.id;
    setState(() {
      _saving = true;
      _summary = results.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join('\n');
    });
    if (userId != null) {
      await ref
          .read(contentRepositoryProvider)
          .saveCalculator(
            userId: userId,
            calcType: widget.type,
            inputs: {
              'weight_kg': _kg,
              'height_cm': _cm,
              'age': int.tryParse(_age.text),
              'gender': _male ? 'male' : 'female',
              'activity_level': _activity,
              'goal': _goal,
              'calories_target': _calories.text,
              'neck_cm': _neck.text,
              'waist_cm': _waist.text,
            },
            results: results,
            unitSystem: _imperial ? 'imperial' : 'metric',
          );
      final error = await ref
          .read(authControllerProvider.notifier)
          .updateProfile({
            'weight_kg': _kg,
            'height_cm': _cm.round(),
            'age': int.tryParse(_age.text),
            'gender': _male ? 'male' : 'female',
            'xp': (profile?.xp ?? 0) + 25,
          });
      // The result stays on screen; the profile sync error is only logged.
      if (error != null) debugPrint('Calculator profile sync failed: $error');
    }
    if (!mounted) return;
    setState(() => _saving = false);
    await showMaxxAlert(
      context,
      title: 'Analysis Complete',
      message: 'Saved. +25 XP',
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaxxPage(
      title: widget.type.replaceAll('_', ' ').toUpperCase(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('FROM YOUR PROFILE'),
          SwitchListTile.adaptive(
            value: _imperial,
            title: const Text('Imperial units'),
            onChanged: (value) => setState(() => _imperial = value),
          ),
          TextField(
            controller: _weight,
            decoration: const InputDecoration(labelText: 'Weight'),
          ),
          TextField(
            controller: _height,
            decoration: const InputDecoration(labelText: 'Height'),
          ),
          if (widget.type == 'calorie' ||
              widget.type == 'ffmi' ||
              widget.type == 'bmi_bodyfat')
            TextField(
              controller: _age,
              decoration: const InputDecoration(labelText: 'Age'),
            ),
          if (widget.type == 'calorie') ...[
            SwitchListTile.adaptive(
              value: _male,
              title: const Text('Male'),
              onChanged: (value) => setState(() => _male = value),
            ),
            DropdownButton<String>(
              value: _activity,
              items: const [
                DropdownMenuItem(value: 'sedentary', child: Text('Sedentary')),
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'moderate', child: Text('Moderate')),
                DropdownMenuItem(
                  value: 'very_active',
                  child: Text('Very active'),
                ),
                DropdownMenuItem(value: 'athlete', child: Text('Athlete')),
              ],
              onChanged: (value) =>
                  setState(() => _activity = value ?? _activity),
            ),
            DropdownButton<String>(
              value: _goal,
              items: const [
                DropdownMenuItem(value: 'cut', child: Text('Cut')),
                DropdownMenuItem(value: 'recomp', child: Text('Recomp')),
                DropdownMenuItem(value: 'bulk', child: Text('Bulk')),
              ],
              onChanged: (value) => setState(() => _goal = value ?? _goal),
            ),
          ],
          if (widget.type == 'hydration')
            DropdownButton<String>(
              value: _climate,
              items: const [
                DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                DropdownMenuItem(value: 'Hot', child: Text('Hot')),
              ],
              onChanged: (value) =>
                  setState(() => _climate = value ?? _climate),
            ),
          if (widget.type == 'sleep') ...[
            TextField(
              controller: _wakeHour,
              decoration: const InputDecoration(labelText: 'Wake hour'),
            ),
            TextField(
              controller: _wakeMinute,
              decoration: const InputDecoration(labelText: 'Wake minute'),
            ),
            SwitchListTile.adaptive(
              value: _wakePm,
              title: const Text('PM'),
              onChanged: (value) => setState(() => _wakePm = value),
            ),
            DropdownButton<String>(
              value: _sleepGoal,
              items: const [
                DropdownMenuItem(value: 'standard', child: Text('Standard')),
                DropdownMenuItem(value: 'recovery', child: Text('Recovery')),
                DropdownMenuItem(value: 'max_t', child: Text('Max T')),
              ],
              onChanged: (value) =>
                  setState(() => _sleepGoal = value ?? _sleepGoal),
            ),
          ],
          if (widget.type == 'ffmi' || widget.type == 'bmi_bodyfat')
            TextField(
              controller: _bodyFat,
              decoration: const InputDecoration(labelText: 'Body fat %'),
            ),
          if (widget.type == 'bmi_bodyfat') ...[
            TextField(
              controller: _waist,
              decoration: const InputDecoration(labelText: 'Waist cm'),
            ),
            TextField(
              controller: _neck,
              decoration: const InputDecoration(labelText: 'Neck cm'),
            ),
          ],
          if (widget.type == 'macro')
            TextField(
              controller: _calories,
              decoration: const InputDecoration(labelText: 'Calories'),
            ),
          const SizedBox(height: 12),
          MaxxButton(
            title: 'CALCULATE',
            loading: _saving,
            onPressed: () {
              final result = switch (widget.type) {
                'hydration' => () {
                  final value = BodyMath.hydration(
                    weightKg: _kg,
                    activity: _activity,
                    climate: _climate,
                  );
                  return {
                    'total_ml': value.totalMl,
                    'liters': value.liters,
                    'morning': value.morning,
                    'evening': value.evening,
                  };
                }(),
                'sleep' => () {
                  final value = BodyMath.sleep(
                    wakeHour: int.tryParse(_wakeHour.text) ?? 7,
                    wakeMinute: int.tryParse(_wakeMinute.text) ?? 0,
                    wakeIsPm: _wakePm,
                    sleepGoal: _sleepGoal,
                  );
                  return {
                    'total_hours': value.totalHours,
                    'bedtimes': value.windows
                        .map((window) => window.bedtime)
                        .join(', '),
                    'note': value.note,
                  };
                }(),
                'ffmi' => () {
                  final value = BodyMath.ffmi(
                    weightKg: _kg,
                    heightCm: _cm,
                    bodyFatPercent: double.tryParse(_bodyFat.text) ?? 15,
                  );
                  return {
                    'ffmi': value.ffmi.toStringAsFixed(1),
                    'normalized': value.normalized.toStringAsFixed(1),
                    'rating': value.rating,
                  };
                }(),
                'bmi_bodyfat' => () {
                  final value = BodyMath.bmi(
                    weightKg: _kg,
                    heightCm: _cm,
                    waistCm: double.tryParse(_waist.text),
                    neckCm: double.tryParse(_neck.text),
                  );
                  return {
                    'bmi': value.bmi.toStringAsFixed(1),
                    'category': value.category,
                    'body_fat': value.bodyFat?.toStringAsFixed(1),
                    'jaw_note': value.jawNote,
                  };
                }(),
                'macro' => () {
                  final value = BodyMath.macros(
                    weightKg: _kg,
                    calories: int.tryParse(_calories.text) ?? 2500,
                  );
                  return {
                    'protein': value.proteinG,
                    'fat': value.fatG,
                    'carbs': value.carbG,
                  };
                }(),
                _ => () {
                  final value = BodyMath.calories(
                    weightKg: _kg,
                    heightCm: _cm,
                    age: int.tryParse(_age.text) ?? 22,
                    male: _male,
                    activity: _activity,
                    goal: _goal,
                  );
                  return {
                    'calories': value.calories,
                    'protein': value.proteinG,
                    'fat': value.fatG,
                    'carbs': value.carbG,
                  };
                }(),
              };
              _save(result);
            },
          ),
          if (_summary != null) ...[
            const SizedBox(height: 16),
            const Text('YOUR DAILY OPTIMAL TARGET'),
            Text(_summary!),
          ],
        ],
      ),
    );
  }
}
