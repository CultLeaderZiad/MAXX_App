class ChoiceItem {
  const ChoiceItem({required this.key, required this.label, this.detail});

  final String key;
  final String label;
  final String? detail;
}

class PlanCardData {
  const PlanCardData({
    required this.key,
    required this.name,
    required this.tagline,
    required this.price,
    required this.features,
    required this.excluded,
    this.popular = false,
  });

  final String key;
  final String name;
  final String tagline;
  final String price;
  final List<String> features;
  final List<String> excluded;
  final bool popular;
}

class ScenarioData {
  const ScenarioData({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.description,
    required this.plan,
    required this.category,
  });

  final String id;
  final String title;
  final String difficulty;
  final String description;
  final String plan;
  final String category;
}

class ModuleData {
  const ModuleData({
    required this.id,
    required this.title,
    required this.plan,
    required this.duration,
    required this.xp,
    required this.content,
    required this.challenge,
  });

  final int id;
  final String title;
  final String plan;
  final String duration;
  final int xp;
  final String content;
  final String challenge;
}

const goalOptions = <ChoiceItem>[
  ChoiceItem(key: 'Beginner', label: 'Beginner'),
  ChoiceItem(key: 'Intermediate', label: 'Intermediate'),
  ChoiceItem(key: 'Pro', label: 'Pro'),
  ChoiceItem(key: 'WorldClass', label: 'World Class'),
];

const weakSpotOptions = <ChoiceItem>[
  ChoiceItem(key: 'weak_jaw', label: 'Weak jaw / no definition'),
  ChoiceItem(key: 'bad_posture', label: 'Bad posture / hunched'),
  ChoiceItem(key: 'low_energy', label: 'Low energy / brain fog'),
  ChoiceItem(key: 'porn_habit', label: 'Porn / masturbation habit'),
  ChoiceItem(key: 'no_confidence', label: 'No confidence with girls'),
  ChoiceItem(key: 'weak_social', label: 'Weak social media'),
  ChoiceItem(key: 'low_motivation', label: 'Low motivation'),
  ChoiceItem(key: 'skincare', label: 'Skincare / grooming gaps'),
];

const bodyTypes = <ChoiceItem>[
  ChoiceItem(
    key: 'ectomorph',
    label: 'Ectomorph',
    detail: 'Lean & long, difficulty building muscle',
  ),
  ChoiceItem(
    key: 'mesomorph',
    label: 'Mesomorph',
    detail: 'Athletic build, gains muscle easily',
  ),
  ChoiceItem(
    key: 'endomorph',
    label: 'Endomorph',
    detail: 'Wider build, gains weight easily',
  ),
];

const fitnessGoals = <ChoiceItem>[
  ChoiceItem(key: 'build_muscle', label: 'Build Muscle'),
  ChoiceItem(key: 'lose_fat', label: 'Lose Fat'),
  ChoiceItem(key: 'jawline', label: 'Sharp Jawline'),
  ChoiceItem(key: 'posture', label: 'Fix Posture'),
  ChoiceItem(key: 'confidence', label: 'Build Confidence'),
  ChoiceItem(key: 'discipline', label: 'Discipline & Focus'),
  ChoiceItem(key: 'attract', label: 'Attract Women'),
  ChoiceItem(key: 'looksmax', label: 'Full Looksmax'),
];

const playTypes = <ChoiceItem>[
  ChoiceItem(
    key: 'grind',
    label: 'The Grind',
    detail: 'Hardcore discipline, daily missions, no excuses',
  ),
  ChoiceItem(
    key: 'balanced',
    label: 'Balanced Alpha',
    detail: 'Steady progress with recovery days built in',
  ),
  ChoiceItem(
    key: 'sigma',
    label: 'Sigma Mode',
    detail: 'Full protocol — body, mind, social dominance',
  ),
];

const activityLevels = ['Sedentary', 'Light', 'Moderate', 'Active', 'Athlete'];

const planCards = <PlanCardData>[
  PlanCardData(
    key: 'grind',
    name: 'GRIND',
    tagline: 'Foundations of Dominance',
    price: r'$9.99',
    features: [
      'Jaw & face training programs',
      'Full body workout library',
      'NoFap tracker + streaks',
      'Daily wisdom drops',
      'Community access',
    ],
    excluded: ['AI Face Coach', 'Profile audit', 'Convo simulator'],
  ),
  PlanCardData(
    key: 'alpha',
    name: 'ALPHA',
    tagline: 'Engineered for Ascension',
    price: r'$19.99',
    popular: true,
    features: [
      'Everything in Grind',
      'AI Face Coach (Gemini)',
      'Profile audit (3/mo)',
      'Brotherhood feed access',
      'Convo simulator (3/mo)',
      'Priority support',
    ],
    excluded: [],
  ),
  PlanCardData(
    key: 'sigma',
    name: 'SIGMA',
    tagline: 'The Final Form',
    price: r'$34.99',
    features: [
      'Everything in Alpha',
      'Unlimited AI sessions',
      'Unlimited convo simulator',
      'Early feature access',
      '1-on-1 session (monthly)',
    ],
    excluded: [],
  ),
];

const protocols = <ChoiceItem>[
  ChoiceItem(
    key: 'trial',
    label: 'Trial Protocol',
    detail: 'Complete 1 Workout|Read Wisdom Drops|Basic App Access',
  ),
  ChoiceItem(
    key: 'alpha',
    label: 'Alpha Protocol',
    detail: 'Access Alpha Training Programs|Unlock Convo Lab AI|Confidence Audio Modules|Custom Diet Tracking',
  ),
  ChoiceItem(
    key: 'grind',
    label: 'Grind Protocol',
    detail: 'Advanced Body Calculations|Pro Supplement Scaffolding|Priority Gym Routines',
  ),
  ChoiceItem(
    key: 'sigma',
    label: 'Sigma Protocol',
    detail: 'Unlimited AI Mentor Scenarios|Complete Library Access|Full MAXX Ecosystem Unlocked',
  ),
];

const supplementGoals = [
  'Jawline',
  'Testosterone',
  'Energy',
  'Sexual Health',
  'Skin',
  'Sleep',
  'Focus',
  'Recovery',
];

const supplementCategories = [
  'All',
  'Testosterone',
  'Sleep',
  'Focus',
  'Recovery',
  'Skin',
  'Jaw',
  'General',
];

const foodsToAvoid = [
  'Seed oils',
  'Liquid sugar',
  'Ultra-processed snacks',
  'Alcohol most nights',
  'Late junk calories',
  'Fried fast food',
  'Energy drinks as a meal',
  'Excess soy isolates',
  'Trans fats',
  'Candy breakfasts',
  'Binge sodium',
  'Artificial bulk sauces',
  'Skipping protein',
  'All-day grazing',
  'Untracked takeout',
];

const fuelFoods = [
  'Eggs',
  'Beef',
  'Greek yogurt',
  'Rice',
  'Potatoes',
  'Oats',
  'Olive oil',
  'Fruit',
  'Vegetables',
  'Fish',
  'Whey',
  'Milk',
  'Honey',
  'Salt to taste',
];

const confidenceModules = <ModuleData>[
  ModuleData(
    id: 1,
    title: 'Body Language Blueprint',
    plan: 'trial',
    duration: '5 min',
    xp: 30,
    content: 'Your body speaks before your mouth opens. Hold eye contact about 3 seconds. Shoulders back, chest open. Slow movement by 20%. Speak from the chest and pause before answering.',
    challenge: 'For the next 24 hours: hold eye contact 1 second longer than feels comfortable.',
  ),
  ModuleData(
    id: 2,
    title: 'Rejection Mastery',
    plan: 'trial',
    duration: '5 min',
    xp: 30,
    content: 'Rejection is data, not judgment. The man who approaches and gets rejected has more data than the man who quit after three tries. Rejection means you are in the game.',
    challenge: 'Ask for something today where the answer might be no.',
  ),
  ModuleData(
    id: 3,
    title: 'Social Dynamics',
    plan: 'alpha',
    duration: '6 min',
    xp: 35,
    content: 'Every room has a hierarchy. Enter calmly. Lead by making a decision: suggest the venue. People follow those who move with certainty.',
    challenge:
        'In your next social situation, speak 30% less than usual. Observe.',
  ),
  ModuleData(
    id: 4,
    title: 'Scarcity and Value',
    plan: 'alpha',
    duration: '5 min',
    xp: 30,
    content: 'Availability kills attraction. Have things you will not cancel: training, reading, work.',
    challenge: 'Today: do not cancel any plan for anyone who does not deserve that priority.',
  ),
  ModuleData(
    id: 5,
    title: 'Identity vs Performance',
    plan: 'alpha',
    duration: '6 min',
    xp: 35,
    content: 'Most men perform confidence. Real confidence does not need approval and does not need to win every argument.',
    challenge: 'Notice one moment today when you seek approval. Catch it. Do not act on it.',
  ),
  ModuleData(
    id: 6,
    title: 'Sigma Presence',
    plan: 'sigma',
    duration: '7 min',
    xp: 50,
    content: 'Sigma is an operating mode, not a social rank. You do not need the room to recognize you. You are not performing for the room.',
    challenge: 'Define one personal standard today that you will not explain to anyone.',
  ),
  ModuleData(
    id: 7,
    title: 'Voice Tonality Mastery',
    plan: 'grind',
    duration: '5 min',
    xp: 35,
    content: 'Speak from the diaphragm. Drop your pitch at the end of sentences. Slightly slower than conversational speed. Pauses are power.',
    challenge: 'Record yourself talking for 2 minutes. Listen back. Identify one thing to improve.',
  ),
  ModuleData(
    id: 8,
    title: 'Emotional Control Under Pressure',
    plan: 'grind',
    duration: '6 min',
    xp: 40,
    content: 'Emotions are data, not directives. When provoked: breathe once, think twice, speak once. Do not decide at the peak of emotion.',
    challenge: 'Today, when you feel irritated or anxious, wait 10 seconds before responding.',
  ),
  ModuleData(
    id: 9,
    title: 'Storytelling & Narrative Power',
    plan: 'alpha',
    duration: '7 min',
    xp: 45,
    content: 'Facts tell. Stories sell. Structure: setup, tension, resolution. Specific details hit harder than generic nouns.',
    challenge: 'Prepare one 2-minute personal story. Tell it to someone today.',
  ),
  ModuleData(
    id: 10,
    title: 'The Abundance Mindset',
    plan: 'sigma',
    duration: '8 min',
    xp: 55,
    content: 'Scarcity says this is the only chance. Abundance says this is one of many. If this does not work, another will.',
    challenge: 'Write one backup option for a goal you have been treating as all-or-nothing.',
  ),
];

const convoGuidelines = <String>[
  'Frame Control',
  'Listening & Calibration',
  'Openers That Work',
  'Escalation Ladder',
  'Professional Communication',
];

const convoScenarios = <ScenarioData>[
  ScenarioData(
    id: 'maxx_mentor',
    title: 'MAXX AI Mentor',
    difficulty: 'MEDIUM',
    description: 'Discuss goals, strategies, and mindset.',
    plan: 'alpha',
    category: 'mentor',
  ),
  ScenarioData(
    id: 'porn_avoidance',
    title: 'Brain Rewire (Stop Porn)',
    difficulty: 'HARD',
    description: 'Handle urges and rewire your reward system.',
    plan: 'grind',
    category: 'social',
  ),
  ScenarioData(
    id: 'money_mastery',
    title: 'Wealth Strategist',
    difficulty: 'MEDIUM',
    description: 'Identify high-value skills and money routes.',
    plan: 'alpha',
    category: 'professional',
  ),
  ScenarioData(
    id: 'skill_acquisition',
    title: 'The Polymath (Learn Fast)',
    difficulty: 'MEDIUM',
    description: 'Learn anything faster with deliberate practice.',
    plan: 'alpha',
    category: 'mentor',
  ),
  ScenarioData(
    id: 'speak_women',
    title: 'Master Social Calibration',
    difficulty: 'MEDIUM',
    description: 'Speak to women naturally with less anxiety.',
    plan: 'grind',
    category: 'dating',
  ),
  ScenarioData(
    id: 'first_date',
    title: 'First Date',
    difficulty: 'EASY',
    description: 'Break the ice and build rapport over coffee.',
    plan: 'trial',
    category: 'dating',
  ),
  ScenarioData(
    id: 'cold_approach',
    title: 'Street Cold Approach',
    difficulty: 'HARD',
    description: 'Stop her on the street naturally.',
    plan: 'trial',
    category: 'dating',
  ),
  ScenarioData(
    id: 'gym_approach',
    title: 'Gym Approach',
    difficulty: 'HARD',
    description: 'Navigate the gym environment.',
    plan: 'grind',
    category: 'dating',
  ),
  ScenarioData(
    id: 'bar_approach',
    title: 'Bar / Club Approach',
    difficulty: 'MEDIUM',
    description: 'High energy social opening.',
    plan: 'grind',
    category: 'dating',
  ),
  ScenarioData(
    id: 'library_approach',
    title: 'Library / Bookstore Approach',
    difficulty: 'MEDIUM',
    description: 'A quieter, calibrated opener.',
    plan: 'alpha',
    category: 'dating',
  ),
  ScenarioData(
    id: 'number_close',
    title: 'The Number Close',
    difficulty: 'MEDIUM',
    description: 'Move from conversation to a number.',
    plan: 'alpha',
    category: 'dating',
  ),
  ScenarioData(
    id: 'texting_game',
    title: 'Texting Game',
    difficulty: 'EASY',
    description: 'Keep texting interesting without chasing.',
    plan: 'sigma',
    category: 'dating',
  ),
  ScenarioData(
    id: 'salary_negotiation',
    title: 'Salary Negotiation',
    difficulty: 'MEDIUM',
    description: 'Hold a number with a hiring manager.',
    plan: 'grind',
    category: 'professional',
  ),
  ScenarioData(
    id: 'conflict_frame',
    title: 'Hold Your Frame',
    difficulty: 'MEDIUM',
    description: 'Disagree without collapsing.',
    plan: 'alpha',
    category: 'social',
  ),
  ScenarioData(
    id: 'group_social',
    title: 'Group Social',
    difficulty: 'HARD',
    description: 'Join a group without forcing it.',
    plan: 'alpha',
    category: 'social',
  ),
  ScenarioData(
    id: 'friend_zone_escape',
    title: 'Friend Zone Escape',
    difficulty: 'HARD',
    description: 'Change the frame of a friendship.',
    plan: 'grind',
    category: 'dating',
  ),
  ScenarioData(
    id: 'mentor_connection',
    title: 'Mentor Connection',
    difficulty: 'MEDIUM',
    description: 'Ask for guidance without being needy.',
    plan: 'trial',
    category: 'professional',
  ),
  ScenarioData(
    id: 'group_amog',
    title: 'Group Dominance (AMOG)',
    difficulty: 'HARD',
    description: 'Stay composed when challenged in a group.',
    plan: 'sigma',
    category: 'social',
  ),
  ScenarioData(
    id: 'ex_conversation',
    title: 'Post-Breakup Frame',
    difficulty: 'HARD',
    description: 'Talk after a breakup without chasing.',
    plan: 'alpha',
    category: 'dating',
  ),
  ScenarioData(
    id: 'interview_alpha',
    title: 'Leadership Interview',
    difficulty: 'MEDIUM',
    description: 'Interview like someone who leads.',
    plan: 'grind',
    category: 'professional',
  ),
  ScenarioData(
    id: 'networking_event',
    title: 'Networking Event Power Move',
    difficulty: 'MEDIUM',
    description: 'Work a room with intent.',
    plan: 'grind',
    category: 'professional',
  ),
  ScenarioData(
    id: 'confrontation',
    title: 'Verbal Confrontation',
    difficulty: 'HARD',
    description: 'Respond when someone pushes.',
    plan: 'alpha',
    category: 'social',
  ),
  ScenarioData(
    id: 'social_proof',
    title: 'The Social Proof Approach',
    difficulty: 'MEDIUM',
    description: 'Open with context instead of a line.',
    plan: 'alpha',
    category: 'dating',
  ),
  ScenarioData(
    id: 'boundary_setting',
    title: 'Setting Boundaries',
    difficulty: 'MEDIUM',
    description: 'Say no without a speech.',
    plan: 'trial',
    category: 'social',
  ),
  ScenarioData(
    id: 'public_speaking',
    title: 'Public Speaking Challenge',
    difficulty: 'HARD',
    description: 'Hold a room for a minute.',
    plan: 'sigma',
    category: 'professional',
  ),
  ScenarioData(
    id: 'parent_conversation',
    title: 'Serious Talk with Parents',
    difficulty: 'MEDIUM',
    description: 'A hard conversation at home.',
    plan: 'grind',
    category: 'social',
  ),
  ScenarioData(
    id: 'dating_app_openers',
    title: 'Dating App Texting',
    difficulty: 'EASY',
    description: 'Open a match without a gimmick.',
    plan: 'trial',
    category: 'dating',
  ),
  ScenarioData(
    id: 'gym_approach_v2',
    title: 'Gym Approach (Advanced)',
    difficulty: 'MEDIUM',
    description: 'A second pass at gym calibration.',
    plan: 'trial',
    category: 'dating',
  ),
];

const calculatorTypes = <ChoiceItem>[
  ChoiceItem(key: 'calorie', label: 'Calorie Calculator'),
  ChoiceItem(key: 'hydration', label: 'Hydration Calculator'),
  ChoiceItem(key: 'sleep', label: 'Sleep Calculator'),
  ChoiceItem(key: 'ffmi', label: 'Fat-Free Mass Index'),
  ChoiceItem(key: 'bmi_bodyfat', label: 'BMI + Body Fat'),
  ChoiceItem(key: 'macro', label: 'Macro Nutrients'),
];

const supportFaqs = <ChoiceItem>[
  ChoiceItem(
    key: 'trial',
    label: 'When does the trial charge?',
    detail: 'The mock checkout starts a 7-day trial. No card is captured in this build.',
  ),
  ChoiceItem(
    key: 'face',
    label: 'Is facial data stored?',
    detail: 'This rebuild does not upload face meshes. Face Coach Pro was never implemented.',
  ),
  ChoiceItem(
    key: 'ai',
    label: 'Which AI engine answers?',
    detail: 'Conversation and profile audit call the FastAPI backend, which uses Gemini when GEMINI_API_KEY is set.',
  ),
  ChoiceItem(
    key: 'missions',
    label: 'Can I edit daily missions?',
    detail: 'Home shows three default missions and writes completion back when a daily_missions row exists.',
  ),
  ChoiceItem(
    key: 'cancel',
    label: 'How do I cancel?',
    detail: 'Settings explains cancellation. Billing is still a mock checkout, matching the Expo app.',
  ),
  ChoiceItem(
    key: 'account',
    label: 'How do I delete my account?',
    detail: 'The current app only signs you out. Account deletion is not implemented on the server.',
  ),
];
