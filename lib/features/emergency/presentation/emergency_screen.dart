import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  var _sos = true;
  var _countdown = 30;
  var _phase = 0;
  var _breath = 4;
  final _tasks = [false, false, false];
  Timer? _timer;
  static const _phases = ['Inhale', 'Hold', 'Exhale', 'Hold'];
  static const _labels = ['20 push-ups', 'Cold shower', 'Walk outside'];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_sos) {
      if (_countdown <= 1) {
        setState(() => _sos = false);
      } else {
        setState(() => _countdown -= 1);
      }
      return;
    }
    if (_breath <= 1) {
      setState(() {
        _phase = (_phase + 1) % 4;
        _breath = 4;
      });
    } else {
      setState(() => _breath -= 1);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final anyChecked = _tasks.any((checked) => checked);
    return MaxxPage(
      title: 'EMERGENCY MODE',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (_sos) ...[
            const Text(
              "DON'T GIVE UP",
              style: TextStyle(fontFamily: 'Cinzel', fontSize: 32),
            ),
            Text(
              'HELP  $_countdown',
              style: TextStyle(color: colors.red, fontSize: 48),
            ),
            const Text('HOLD THE LINE'),
          ] else ...[
            Text(
              _phases[_phase],
              style: TextStyle(color: colors.gold, fontSize: 36),
            ),
            Text('$_breath s'),
            const Text('Hold 4s · Exhale 4s · Repeat 3x'),
            const SizedBox(height: 16),
            const Text('STEP 2 — PHYSICAL ACTION (CHECK 1+)'),
            for (var i = 0; i < _labels.length; i++)
              CheckboxListTile(
                value: _tasks[i],
                title: Text(_labels[i]),
                onChanged: (value) =>
                    setState(() => _tasks[i] = value ?? false),
              ),
            MaxxButton(
              title: 'I Survived (Close)',
              enabled: anyChecked,
              onPressed: () => safeBack(context),
            ),
            const Text('Must complete 1 physical task to exit.'),
          ],
        ],
      ),
    );
  }
}
