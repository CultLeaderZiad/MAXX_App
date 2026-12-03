import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/features/focus/domain/convo_script.dart';

void main() {
  test('scenario greetings and offline replies match the Expo script', () {
    expect(
      convoEntryFallback('cold_approach'),
      'Oh... um, hi? Can I help you?',
    );
    expect(
      convoSendFallback('first_date'),
      "That's interesting... tell me more about yourself.",
    );
    expect(
      convoEntryFallback('unknown_scene'),
      "Let's begin the scenario. Go ahead.",
    );
    expect(
      convoSendFallback('unknown_scene'),
      'Hmm, let me think about that. Tell me more.',
    );
  });

  test('reply text prefers reply, then message, then the fallback', () {
    expect(
      convoReplyText({'reply': 'Hold the frame.'}, fallback: 'fallback'),
      'Hold the frame.',
    );
    expect(
      convoReplyText({'message': 'Try again.'}, fallback: 'fallback'),
      'Try again.',
    );
    expect(convoReplyText({'reply': ''}, fallback: 'fallback'), 'fallback');
  });
}
