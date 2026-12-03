import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/coach/data/coach_repository.dart';

/// Offline coach with scripted, rule-based answers. Deterministic so the demo
/// and the tests behave the same every time.
class DemoCoachRepository implements CoachRepository {
  const DemoCoachRepository();

  @override
  Future<String> reply({
    required String scenario,
    required List<JsonMap> history,
    required String message,
    String? imageBase64,
    String? model,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final turn = history.where((m) => m['role'] == 'user').length;
    final script = _scripts[scenario] ?? _scripts['default']!;
    final line = script[turn % script.length];
    final feedback = _feedback(message);
    return feedback == null ? line : '$line\n\nCoach note: $feedback';
  }

  /// The on-device keyword filter already ran; the demo approves the rest.
  @override
  Future<String?> moderate(String content) async => null;

  @override
  Future<JsonMap> auditProfile({
    required String platform,
    required String bio,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final text = bio.trim();
    final words = text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
    final hasNumber = RegExp(r'\d').hasMatch(text);
    final hasQuestion = text.contains('?');
    final strengths = <String>[
      if (words >= 8) 'Gives people enough to start a conversation',
      if (hasNumber) 'Specific details make it memorable',
      if (hasQuestion) 'Ends with a hook people can reply to',
      if (words > 0 && words <= 40) 'Short and easy to scan',
    ];
    final improvements = <String>[
      if (words < 8) 'Too short — add one hobby and one goal',
      if (words > 40) 'Too long — cut it to two lines',
      if (!hasNumber) 'Add one concrete detail (a place, a number, a skill)',
      if (!hasQuestion) 'Finish with a light question or invitation',
    ];
    var score = 4 + strengths.length * 1.5 - (words < 8 ? 1 : 0);
    score = score.clamp(1, 10).toDouble();
    return {
      'score': score,
      'strengths': strengths.isEmpty ? ['Clean starting point'] : strengths,
      'improvements': improvements,
      'rewritten_bio': text.isEmpty
          ? 'Lifting, learning and building something of my own. '
                'Best coffee spot in town?'
          : '${text.replaceAll(RegExp(r'\s+'), ' ')}'
                '${hasQuestion ? '' : ' What are you working on this year?'}',
      'quick_wins': [
        'Use a clear, smiling photo as your first picture',
        'Show one activity you do, not just selfies',
        'Match the tone of $platform: short and confident',
      ],
    };
  }

  String? _feedback(String message) {
    final text = message.trim();
    if (text.length < 8) {
      return 'Short answers can read as low interest. Add a detail or a '
          'question.';
    }
    if (text.toLowerCase().startsWith('sorry')) {
      return 'No need to apologise. Lead with confidence.';
    }
    if (text.contains('?')) return 'Good — questions keep it flowing.';
    return null;
  }

  static const _scripts = <String, List<String>>{
    'maxx_mentor': [
      'Good to see you. What is the one goal you want to hit in the next 30 days?',
      'Break that goal into a daily action you can do in under 20 minutes. What would it be?',
      'Put it on your calendar for the same time every day. What usually stops you from following through?',
      'Plan for that obstacle now: if it happens, what will you do instead?',
    ],
    'porn_avoidance': [
      'Urges peak and pass in about 15 minutes. What triggered this one?',
      'Change your state now: 20 push-ups or a cold splash of water. Then tell me how you feel.',
      'Every urge you ride out weakens the habit loop. What will you do with the next hour?',
    ],
    'default': [
      'Hey! Nice to meet you. What brings you here today?',
      'That sounds interesting — tell me more about that.',
      'Ha, I like that. What do you do when you are not working?',
      'We should continue this over coffee sometime. What do you think?',
    ],
  };
}
