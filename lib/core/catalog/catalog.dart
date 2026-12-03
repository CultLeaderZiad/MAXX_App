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
    detail: 'Full protocol — body, mind and habits, every day',
  ),
];

const activityLevels = ['Sedentary', 'Light', 'Moderate', 'Active', 'Athlete'];

const planCards = <PlanCardData>[
  PlanCardData(
    key: 'grind',
    name: 'GRIND',
    tagline: 'Build the base at home',
    price: r'$9.99',
    features: [
      'Home workout programs, no gym needed',
      'Body calculators by weight and goal',
      'Streak and NoFap tracker',
      'Daily wisdom drops',
    ],
    excluded: ['Confidence modules', 'Full mind library'],
  ),
  PlanCardData(
    key: 'alpha',
    name: 'ALPHA',
    tagline: 'Body and mind, together',
    price: r'$19.99',
    popular: true,
    features: [
      'Everything in Grind',
      'Confidence modules',
      'Full mind library: books, podcasts, videos',
      'Supplement guide and stack builder',
    ],
    excluded: [],
  ),
  PlanCardData(
    key: 'sigma',
    name: 'SIGMA',
    tagline: 'Everything, first',
    price: r'$34.99',
    features: [
      'Everything in Alpha',
      'All premium programs',
      'Early access to new programs',
    ],
    excluded: [],
  ),
];

const protocols = <ChoiceItem>[
  ChoiceItem(
    key: 'trial',
    label: 'Trial',
    detail: 'Home workouts|Daily wisdom|Streak tracking',
  ),
  ChoiceItem(
    key: 'grind',
    label: 'Grind',
    detail: 'All home programs|Body calculators|NoFap tracker',
  ),
  ChoiceItem(
    key: 'alpha',
    label: 'Alpha',
    detail: 'Confidence modules|Full mind library|Supplement guide',
  ),
  ChoiceItem(
    key: 'sigma',
    label: 'Sigma',
    detail: 'All premium programs|Early access',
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
    key: 'offline',
    label: 'Where is my data stored?',
    detail:
        'In demo mode everything stays on this device. Nothing is uploaded.',
  ),
  ChoiceItem(
    key: 'equipment',
    label: 'Do I need gym equipment?',
    detail: 'No. Every exercise lists a home substitute: a backpack, water jugs, a towel, a door frame or a chair.',
  ),
  ChoiceItem(
    key: 'missions',
    label: 'Can I edit daily missions?',
    detail: 'Home shows three daily missions. Completing one adds XP and keeps your streak alive.',
  ),
  ChoiceItem(
    key: 'billing',
    label: 'How does billing work?',
    detail: 'Checkout opens the payment provider (Whop or PayPal) when it is connected. In demo mode no payment is taken.',
  ),
];
