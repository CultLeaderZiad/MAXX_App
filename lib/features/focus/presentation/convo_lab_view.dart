import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/catalog/catalog.dart';
import 'package:maxx/core/network/backend_api.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/theme/maxx_theme.dart';
import 'package:maxx/core/widgets/maxx_widgets.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/focus/domain/convo_script.dart';
import 'package:maxx/features/plans/domain/plan_gate.dart';
import 'package:url_launcher/url_launcher.dart';

class ConvoLabView extends ConsumerStatefulWidget {
  const ConvoLabView({this.initialScenario, super.key});

  final String? initialScenario;

  @override
  ConsumerState<ConvoLabView> createState() => _ConvoLabViewState();
}

class _ConvoLabViewState extends ConsumerState<ConvoLabView> {
  String _filter = 'all';
  ScenarioData? _scenario;
  ScenarioData? _pending;
  final _messages = <JsonMap>[];
  final _input = TextEditingController();
  final _apiKey = TextEditingController();
  var _savedKey = '';
  var _model = 'gemini-2.0-flash';
  var _sending = false;
  var _recording = false;
  String? _imageBase64;
  Timer? _recordTimer;
  var _enteredInitial = false;

  @override
  void initState() {
    super.initState();
    final store = ref.read(keyValueStoreProvider);
    final storedKey = store.getString('maxx_convo_api_key') ?? '';
    final storedModel = store.getString('maxx_convo_model');
    _savedKey = storedKey;
    _apiKey.text = storedKey;
    if (storedModel != null &&
        storedModel.isNotEmpty &&
        storedModel != 'gemini-1.5-flash') {
      _model = storedModel;
    }
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _input.dispose();
    _apiKey.dispose();
    super.dispose();
  }

  Future<void> _enter(ScenarioData scenario) async {
    setState(() {
      _scenario = scenario;
      _messages.clear();
      _sending = true;
    });
    final reply = await _ask(
      scenario: scenario,
      history: const [],
      userMessage: convoGreeting,
      imageBase64: null,
      entry: true,
    );
    if (!mounted) return;
    setState(() {
      _messages.add({'role': 'assistant', 'content': reply});
      _sending = false;
    });
  }

  Future<String> _ask({
    required ScenarioData scenario,
    required List<JsonMap> history,
    required String userMessage,
    required String? imageBase64,
    required bool entry,
  }) async {
    try {
      final token = ref
          .read(authRepositoryProvider)
          .currentSession()
          ?.accessToken;
      final api = BackendApi(token: token);
      final reply = await api.post('/api/conversation', {
        'scenario': scenario.id,
        'messages': [
          for (final message in history)
            {
              'role': readString(message, 'role'),
              'content': readString(message, 'content'),
            },
        ],
        'user_message': userMessage,
        'api_key': _savedKey.isEmpty ? null : _savedKey,
        'image_base64': imageBase64,
        'model': _model,
      });
      return convoReplyText(
        reply,
        fallback: entry ? convoEntryFallback(scenario.id) : 'I see...',
      );
    } on Exception {
      return entry
          ? convoEntryFallback(scenario.id)
          : convoSendFallback(scenario.id);
    }
  }

  Future<void> _send() async {
    final scenario = _scenario;
    final text = _input.text.trim();
    final image = _imageBase64;
    if (scenario == null || _sending) return;
    if (text.isEmpty && image == null) return;
    final history = [..._messages];
    setState(() {
      _sending = true;
      _messages.add({
        'role': 'user',
        'content': text.isEmpty ? '[Image]' : text,
        'image': ?image,
      });
      _input.clear();
      _imageBase64 = null;
    });
    final reply = await _ask(
      scenario: scenario,
      history: history,
      userMessage: text,
      imageBase64: image,
      entry: false,
    );
    if (!mounted) return;
    setState(() {
      _messages.add({'role': 'assistant', 'content': reply});
      _sending = false;
    });
  }

  void _toggleRecording() {
    HapticFeedback.mediumImpact();
    if (_recording) {
      _recordTimer?.cancel();
      setState(() => _recording = false);
      return;
    }
    setState(() => _recording = true);
    _recordTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _recording = false;
        _input.text = convoRecordingLine;
      });
    });
  }

  Future<void> _saveKey() async {
    final store = ref.read(keyValueStoreProvider);
    await store.setString('maxx_convo_api_key', _apiKey.text);
    await store.setString('maxx_convo_model', _model);
    final pending = _pending;
    setState(() {
      _savedKey = _apiKey.text;
      _pending = null;
    });
    if (pending != null) await _enter(pending);
  }

  @override
  Widget build(BuildContext context) {
    final gate = PlanGate(ref.watch(authControllerProvider).profile);
    if (!_enteredInitial &&
        widget.initialScenario != null &&
        gate.canAccess('convo_lab')) {
      for (final scenario in convoScenarios) {
        if (scenario.id == widget.initialScenario && gate.canAccess(scenario.plan)) {
          _enteredInitial = true;
          if (_savedKey.isNotEmpty) {
            Future<void>.microtask(() => _enter(scenario));
          }
        }
      }
      _enteredInitial = true;
    }
    if (!gate.canAccess('convo_lab')) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, color: context.maxx.gold, size: 48),
              const SizedBox(height: 20),
              const Text(
                'ALPHA ACCESS REQUIRED',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Cinzel', fontSize: 20),
              ),
              const SizedBox(height: 12),
              const Text(
                'The Convo Lab AI Simulator is available exclusively for Alpha and Sigma members. Upgrade your plan to unlock 22+ conversation scenarios, AI coaching, and real-time practice.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              MaxxButton(
                title: 'UPGRADE NOW',
                onPressed: () {
                  final message = gate.gateMessage('convo_lab');
                  if (message != null) {
                    ref.read(premiumPromptProvider.notifier).show(message);
                  }
                },
              ),
            ],
          ),
        ),
      );
    }
    final scenario = _scenario;
    if (scenario == null) {
      final visible = convoScenarios.where(
        (item) => _filter == 'all' || item.category == _filter,
      );
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'CONVO GUIDELINES'),
          for (final guide in convoGuidelines) Text('• $guide'),
          Row(
            children: [
              const Expanded(child: Text('SELECT SCENARIO')),
              IconButton(
                onPressed: () => _showSettings(context),
                icon: const Icon(Icons.settings),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final filter in const [
                'all',
                'mentor',
                'dating',
                'social',
                'professional',
              ])
                GestureDetector(
                  onTap: () => setState(() => _filter = filter),
                  child: BadgeChip(label: filter, active: _filter == filter),
                ),
            ],
          ),
          for (final item in visible)
            Opacity(
              opacity: gate.canAccess(item.plan) ? 1 : 0.6,
              child: ListTile(
                title: Text(item.title),
                subtitle: Text(
                  '${item.difficulty} · ${item.plan} · ${item.description}',
                ),
                onTap: () {
                  if (!gate.canAccess(item.plan)) {
                    final message = gate.gateMessage(item.plan);
                    if (message != null) {
                      ref.read(premiumPromptProvider.notifier).show(message);
                    }
                    return;
                  }
                  if (_savedKey.isEmpty) {
                    setState(() => _pending = item);
                    _showSettings(context);
                    return;
                  }
                  _enter(item);
                },
              ),
            ),
        ],
      );
    }
    return Column(
      children: [
        ListTile(
          leading: IconButton(
            onPressed: () => setState(() {
              _scenario = null;
              _messages.clear();
            }),
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(scenario.title, style: TextStyle(color: context.maxx.gold)),
          trailing: IconButton(
            onPressed: () => _showSettings(context),
            icon: const Icon(Icons.settings),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (_messages.isEmpty)
                const Text('Loading AI response...'),
              for (final message in _messages)
                Align(
                  alignment: readString(message, 'role') == 'user'
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: readString(message, 'role') == 'user'
                          ? context.maxx.gold
                          : context.maxx.bgElevated,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(readString(message, 'content')),
                  ),
                ),
              if (_sending) const LoadingSpinner(),
            ],
          ),
        ),
        if (_imageBase64 != null)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Image attached'),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              IconButton(
                onPressed: _toggleRecording,
                icon: Icon(_recording ? Icons.stop_circle : Icons.mic_none),
              ),
              IconButton(
                onPressed: _pickImage,
                icon: const Icon(Icons.image_outlined),
              ),
              Expanded(
                child: TextField(
                  controller: _input,
                  enabled: !_sending && !_recording,
                  decoration: InputDecoration(
                    hintText: _recording ? 'Recording...' : 'Message Agent...',
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              IconButton(
                onPressed: _sending ? null : _send,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _pickImage() {
    unawaited(_loadImage());
  }

  Future<void> _loadImage() async {
    final bytes = await imageBytesPicker();
    if (bytes == null || !mounted) return;
    unawaited(HapticFeedback.lightImpact());
    setState(() => _imageBase64 = base64Encode(bytes));
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.maxx.bgSurface,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text(
                'AI ENGINE SETTINGS',
                style: TextStyle(fontFamily: 'Cinzel', fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                'MAXX Convo Lab uses the Google Gemini API to power real-time AI simulations. You need your own API key to continue.',
              ),
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse('https://aistudio.google.com/app/apikey'),
                ),
                child: const Text('Get Free Gemini API Key'),
              ),
              MaxxField(
                label: 'API KEY',
                controller: _apiKey,
                obscure: true,
                hint: 'Enter your Gemini Key...',
              ),
              const SizedBox(height: 8),
              const Text('MODEL SELECTION'),
              RadioGroup<String>(
                onChanged: (value) => setState(() => _model = value ?? _model),
                groupValue: _model,
                child: const Column(
                  children: [
                    RadioListTile<String>(
                      value: 'gemini-2.0-flash',
                      title: Text('2.0 Flash'),
                      subtitle: Text('New, Fast & Efficient'),
                    ),
                    RadioListTile<String>(
                      value: 'gemini-1.5-pro',
                      title: Text('1.5 Pro'),
                      subtitle: Text('Maximum Intel'),
                    ),
                  ],
                ),
              ),
              MaxxButton(title: 'SAVE CONFIGURATION', onPressed: () {
                Navigator.pop(context);
                _saveKey();
              }),
            ],
          ),
        );
      },
    );
  }
}

/// Image picker isolated so tests can run without the plugin channel.
Future<List<int>?> imageBytesPicker() async {
  final picker = ImagePicker();
  final file = await picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 80,
  );
  if (file == null) return null;
  return file.readAsBytes();
}
