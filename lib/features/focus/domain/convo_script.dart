/// Greeting and offline replies from `frontend/app/(tabs)/focus.tsx`.
const convoGreeting = 'START_CONVERSATION_GREETING';

const convoEntryFallbacks = <String, String>{
  'first_date':
      "Hey, I didn't expect to be this nervous on a first date... What made you choose this place?",
  'cold_approach': 'Oh... um, hi? Can I help you?',
  'salary_negotiation':
      'Thanks for coming in. So, what were you expecting in terms of compensation?',
  'maxx_mentor':
      'I am the MAXX AI Mentor. I have been watching your progress. Tell me, what is your #1 goal right now?',
  'porn_avoidance':
      'The path to rewiring your brain is difficult but necessary. Are you currently facing an urge, or are we planning your reboot protocol?',
  'money_mastery':
      'Wealth is not about what you earned, but what you keep and how you leverage. What is your current income source?',
};

const convoSendFallbacks = <String, String>{
  'first_date': "That's interesting... tell me more about yourself.",
  'cold_approach': 'Oh, um... hi. That was unexpected.',
  'salary_negotiation': 'We were thinking more around the range we discussed.',
  'maxx_mentor':
      'Got it. Based on your goals, we need to look at your daily habits first. What does your morning look like?',
  'porn_avoidance':
      "I understand. Discipline starts with the mind. Let's redirect that energy into your mission. Talk to me.",
  'money_mastery':
      "Leverage is the key. Tell me about your current skillset, and we'll see how to scale it.",
};

const convoRecordingLine =
    'I want to work on my leadership skills... (Simulated Voice)';

String convoEntryFallback(String scenarioId) {
  return convoEntryFallbacks[scenarioId] ??
      "Let's begin the scenario. Go ahead.";
}

String convoSendFallback(String scenarioId) {
  return convoSendFallbacks[scenarioId] ??
      'Hmm, let me think about that. Tell me more.';
}

String convoReplyText(Map<String, Object?> payload, {required String fallback}) {
  final reply = payload['reply'];
  if (reply is String && reply.isNotEmpty) return reply;
  final message = payload['message'];
  if (message is String && message.isNotEmpty) return message;
  return fallback;
}
