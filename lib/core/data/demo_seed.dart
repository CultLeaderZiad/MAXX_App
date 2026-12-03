import 'package:maxx/core/data/password_hash.dart';
import 'package:maxx/core/network/json_read.dart';

/// Credentials of the seeded demo account, shown on the sign-in screen in
/// demo mode. They only exist on the device; nothing is sent anywhere.
abstract final class DemoAccount {
  static const userId = 'demo-user';
  static const email = 'demo@maxx.app';
  static const password = 'MaxxDemo1!';

  /// One-time code accepted by every demo verification step.
  static const otp = '123456';

  /// Account returned by the demo "Continue with Google" button. It is
  /// created on first use, like a real first Google sign-in.
  static const googleEmail = 'demo.google@gmail.com';
  static const googleName = 'Google Demo';
}

/// Realistic seed data for the offline demo. Dates are relative to [now] so
/// the demo always looks current.
Map<String, List<JsonMap>> demoSeed({DateTime? now}) {
  final today = (now ?? DateTime.now()).toUtc();
  String daysAgo(int days) =>
      today.subtract(Duration(days: days)).toIso8601String();
  String dateOnly(int daysAhead) =>
      today.add(Duration(days: daysAhead)).toIso8601String().split('T').first;

  return {
    'profiles': [
      {
        'id': DemoAccount.userId,
        'email': DemoAccount.email,
        'full_name': 'Ziad Sabry',
        'username': 'ziad',
        'bio': 'Building discipline one rep at a time.',
        'role': 'admin',
        'plan': 'alpha',
        'subscription_status': 'active',
        'trial_start': daysAgo(40),
        'trial_end': dateOnly(-33),
        'onboarding_completed': true,
        'xp': 1840,
        'power_level': 7,
        'level_title': 'Warrior',
        'streak_days': 12,
        'height_cm': 180,
        'weight_kg': 78,
        'sleep_hours': 7,
        'activity_level': 'Active',
        'age': 26,
        'gender': 'male',
        'goals': ['Build muscle', 'Sharper jawline', 'Confidence'],
        'weak_spots': ['Posture', 'Sleep'],
        'rank': 'Warrior',
        'body_type': 'mesomorph',
        'play_type': 'balanced',
        'banned': false,
        'created_at': daysAgo(40),
        'last_active': daysAgo(0),
      },
      ..._members(daysAgo),
    ],
    'auth_users': [
      {
        'id': DemoAccount.userId,
        'email': DemoAccount.email,
        'password_hash': hashDemoPassword(
          DemoAccount.email,
          DemoAccount.password,
        ),
        'verified': true,
      },
    ],
    'training_programs': _programs,
    'exercises': _exercises,
    'nutrition_guides': _nutritionGuides,
    'looksmaxx_guides': _looksmaxxGuides,
    'wisdom_cards': _wisdom,
    'mentors': _mentors,
    'streaks': [
      {
        'id': 'streak-daily',
        'user_id': DemoAccount.userId,
        'streak_type': 'daily',
        'current_streak': 12,
        'longest_streak': 21,
      },
      {
        'id': 'streak-nofap',
        'user_id': DemoAccount.userId,
        'streak_type': 'nofap',
        'started_at': daysAgo(9),
        'longest_streak': 30,
      },
    ],
    'workout_completions': [
      for (var i = 0; i < 23; i++)
        {
          'id': 'wc-$i',
          'user_id': DemoAccount.userId,
          'exercise_id': _exercises[i % _exercises.length]['id'],
          'xp_earned': 30,
          'completed_at': daysAgo(i ~/ 2),
        },
    ],
    'badges': [
      {
        'id': 'badge-1',
        'user_id': DemoAccount.userId,
        'name': 'First Blood',
        'description': 'Completed your first workout.',
      },
      {
        'id': 'badge-2',
        'user_id': DemoAccount.userId,
        'name': 'Iron Week',
        'description': 'Seven days in a row.',
      },
    ],
    'supplement_catalog': _supplements,
    'supplement_stacks': <JsonMap>[],
    'library_books': _books,
    'library_videos': _videos,
    'library_creators': <JsonMap>[],
    'favorites': <JsonMap>[],
    'calculator_results': <JsonMap>[],
    'daily_missions': <JsonMap>[],
    'wisdom_favorites': <JsonMap>[],
    'support_tickets': <JsonMap>[],
    'notifications': <JsonMap>[],
    'xp_log': <JsonMap>[],
    'admin_logs': [
      {
        'id': 'log-1',
        'admin_id': DemoAccount.userId,
        'action': 'grant_trial',
        'target_id': 'member-3',
        'created_at': daysAgo(2),
      },
      {
        'id': 'log-2',
        'admin_id': DemoAccount.userId,
        'action': 'ban_user',
        'target_id': 'member-7',
        'created_at': daysAgo(5),
      },
    ],
  };
}

/// Mission list generated for a new day.
List<JsonMap> defaultMissionTasks() => [
  {'title': 'Complete a workout', 'xp': 50, 'completed': false},
  {'title': '10 minutes of mewing practice', 'xp': 20, 'completed': false},
  {'title': 'Read one wisdom card', 'xp': 15, 'completed': false},
  {'title': 'Drink 3 liters of water', 'xp': 15, 'completed': false},
  {'title': 'Lights out before midnight', 'xp': 25, 'completed': false},
];

List<JsonMap> _members(String Function(int) daysAgo) {
  const people = [
    ('Omar Haddad', 'omar_h', 'grind', 'active', 920),
    ('Karim Mansour', 'karim.m', 'alpha', 'active', 2410),
    ('Youssef Adel', 'yadel', 'trial', 'trialing', 140),
    ('Mostafa Nabil', 'mnabil', 'sigma', 'active', 3105),
    ('Hassan Fathy', 'hfathy', 'trial', 'expired', 60),
    ('Ali Samir', 'ali.s', 'grind', 'active', 1275),
    ('Tarek Lotfy', 'tlotfy', 'free', 'expired', 15),
    ('Amr Khaled', 'amrk', 'trial', 'trialing', 310),
  ];
  return [
    for (var i = 0; i < people.length; i++)
      {
        'id': 'member-${i + 1}',
        'email': '${people[i].$2.replaceAll('.', '')}@example.com',
        'full_name': people[i].$1,
        'username': people[i].$2,
        'role': 'user',
        'plan': people[i].$3,
        'subscription_status': people[i].$4,
        'xp': people[i].$5,
        'power_level': people[i].$5 ~/ 300,
        'onboarding_completed': true,
        'banned': i == 6,
        'created_at': daysAgo(3 + i * 4),
        'last_active': daysAgo(i),
      },
  ];
}

const _programs = <JsonMap>[
  {
    'id': 'prog-body-1',
    'category': 'body',
    'title': 'Foundation Strength',
    'subtitle': '3 days a week · compound lifts',
    'description': 'Squat, hinge, push and pull patterns to build a base.',
    'difficulty': 'Beginner',
    'unlock_level': 0,
    'required_plan': 'trial',
    'duration_weeks': 6,
    'sort_order': 1,
    'is_active': true,
  },
  {
    'id': 'prog-body-2',
    'category': 'body',
    'title': 'V-Taper Hypertrophy',
    'subtitle': 'Shoulders, lats and arms',
    'description': 'Higher-volume work for a wider upper body.',
    'difficulty': 'Intermediate',
    'unlock_level': 3,
    'required_plan': 'grind',
    'duration_weeks': 8,
    'sort_order': 2,
    'is_active': true,
  },
  {
    'id': 'prog-posture-1',
    'category': 'posture',
    'title': 'Desk Posture Reset',
    'subtitle': '10 minutes a day',
    'description': 'Open the chest, wake up the upper back, fix forward head.',
    'difficulty': 'Beginner',
    'unlock_level': 0,
    'required_plan': 'trial',
    'duration_weeks': 4,
    'sort_order': 1,
    'is_active': true,
  },
  {
    'id': 'prog-jaw-1',
    'category': 'jaw_face',
    'title': 'Jawline Fundamentals',
    'subtitle': 'Tongue posture and chewing work',
    'description': 'Correct oral posture plus progressive chewing.',
    'difficulty': 'Beginner',
    'unlock_level': 0,
    'required_plan': 'trial',
    'duration_weeks': 8,
    'sort_order': 1,
    'is_active': true,
  },
  {
    'id': 'prog-jaw-2',
    'category': 'jaw_face',
    'title': 'Neck and Jaw Definition',
    'subtitle': 'Neck strength for a sharper profile',
    'description': 'Neck flexion and extension work to frame the jaw.',
    'difficulty': 'Intermediate',
    'unlock_level': 2,
    'required_plan': 'grind',
    'duration_weeks': 6,
    'sort_order': 2,
    'is_active': true,
  },
];

/// Exercise videos verified with YouTube oEmbed on 2026-12-03.
/// `home_swap` is the no-equipment version of a gym lift.
const _exercises = <JsonMap>[
  {
    'id': 'ex-squat',
    'program_id': 'prog-body-1',
    'name': 'Squat',
    'youtube_id': 'ultWZbUMPL8',
    'home_swap': 'Backpack squat',
    'home_swap_youtube_id': 'aclHkVaku9U',
    'sets': 4,
    'rest_seconds': 120,
    'xp_reward': 40,
    'exercise_order': 1,
    'is_active': true,
  },
  {
    'id': 'ex-deadlift',
    'program_id': 'prog-body-1',
    'name': 'Deadlift',
    'youtube_id': 'op9kVnSso6Q',
    'home_swap': 'Single-leg Romanian deadlift',
    'home_swap_youtube_id': 'I6a_9bumsyM',
    'sets': 3,
    'rest_seconds': 150,
    'xp_reward': 40,
    'exercise_order': 2,
    'is_active': true,
  },
  {
    'id': 'ex-pushup',
    'program_id': 'prog-body-1',
    'name': 'Push-up',
    'youtube_id': 'IODxDxX7oi4',
    'sets': 3,
    'rest_seconds': 60,
    'xp_reward': 25,
    'exercise_order': 3,
    'is_active': true,
  },
  {
    'id': 'ex-plank',
    'program_id': 'prog-body-1',
    'name': 'Plank',
    'youtube_id': 'ASdvN_XEl_c',
    'sets': 3,
    'rest_seconds': 45,
    'xp_reward': 20,
    'exercise_order': 4,
    'is_active': true,
  },
  {
    'id': 'ex-ohp',
    'program_id': 'prog-body-2',
    'name': 'Overhead Press',
    'youtube_id': '2yjwXTZQDDI',
    'home_swap': 'Pike push-up',
    'home_swap_youtube_id': 'rWnpH-RGdmA',
    'sets': 4,
    'rest_seconds': 90,
    'xp_reward': 35,
    'exercise_order': 1,
    'is_active': true,
  },
  {
    'id': 'ex-pullup',
    'program_id': 'prog-body-2',
    'name': 'Pull-up',
    'youtube_id': 'eGo4IYlbE5g',
    'home_swap': 'Table or bedsheet row',
    'home_swap_youtube_id': 'OYUxXMGVuuU',
    'sets': 4,
    'rest_seconds': 90,
    'xp_reward': 35,
    'exercise_order': 2,
    'is_active': true,
  },
  {
    'id': 'ex-chin-tuck',
    'program_id': 'prog-posture-1',
    'name': 'Chin Tuck',
    'youtube_id': 'gIBoxQ6AlS0',
    'sets': 3,
    'rest_seconds': 30,
    'xp_reward': 15,
    'exercise_order': 1,
    'is_active': true,
  },
  {
    'id': 'ex-wall-angel',
    'program_id': 'prog-posture-1',
    'name': 'Wall Angel',
    'youtube_id': '7DWlRQ6SrRU',
    'sets': 3,
    'rest_seconds': 30,
    'xp_reward': 15,
    'exercise_order': 2,
    'is_active': true,
  },
  {
    'id': 'ex-mewing',
    'program_id': 'prog-jaw-1',
    'name': 'Mewing Hold',
    'youtube_id': '3Z_Fp9lGrGY',
    'sets': 5,
    'rest_seconds': 30,
    'xp_reward': 20,
    'exercise_order': 1,
    'is_active': true,
  },
  {
    'id': 'ex-chewing',
    'program_id': 'prog-jaw-1',
    'name': 'Hard Chewing',
    'sets': 3,
    'rest_seconds': 60,
    'xp_reward': 20,
    'exercise_order': 2,
    'is_active': true,
  },
  {
    'id': 'ex-neck-curl',
    'program_id': 'prog-jaw-2',
    'name': 'Neck Curl',
    'youtube_id': 'sMjiFV0III4',
    'sets': 3,
    'rest_seconds': 60,
    'xp_reward': 25,
    'exercise_order': 1,
    'is_active': true,
  },
];

const _nutritionGuides = <JsonMap>[
  {
    'id': 'ng-1',
    'title': 'Protein first',
    'subtitle': '1.6–2.2 g per kg of body weight',
    'body_text':
        'Hit your protein target before anything else. Spread it over 3–4 '
        'meals of 30–50 g each: eggs, chicken, fish, Greek yogurt, lentils.',
    'sort_order': 1,
    'is_active': true,
  },
  {
    'id': 'ng-2',
    'title': 'Lean bulk without the fat',
    'subtitle': '+250 kcal over maintenance',
    'body_text':
        'A small surplus keeps fat gain low. Weigh yourself daily, compare '
        'weekly averages, and aim for 0.25–0.5% body weight gain per week.',
    'sort_order': 2,
    'is_active': true,
  },
  {
    'id': 'ng-3',
    'title': 'Hydration',
    'subtitle': '35 ml per kg, more on training days',
    'body_text':
        'Start the day with 500 ml of water. Add electrolytes when you sweat '
        'heavily. Clear urine by midday is a good sign.',
    'sort_order': 3,
    'is_active': true,
  },
];

const _looksmaxxGuides = <JsonMap>[
  {
    'id': 'lg-1',
    'title': 'Skincare in three steps',
    'subtitle': 'Cleanse, moisturise, SPF',
    'category': 'Skin',
    'content':
        'Gentle cleanser morning and night, a light moisturiser, and SPF 30+ '
        'every morning. Add a retinoid at night after a month.',
    'sort_order': 1,
    'is_active': true,
  },
  {
    'id': 'lg-2',
    'title': 'Haircut for your face shape',
    'subtitle': 'Ask for texture and volume on top',
    'category': 'Hair',
    'content':
        'Round faces suit height on top with tight sides; long faces suit '
        'more width at the sides. Bring two reference photos to your barber.',
    'sort_order': 2,
    'is_active': true,
  },
  {
    'id': 'lg-3',
    'title': 'Sleep is the best looksmaxx',
    'subtitle': '7–9 hours, same schedule',
    'category': 'Recovery',
    'content':
        'Consistent sleep reduces puffiness and dark circles and keeps '
        'cortisol down. Dark, cool room; no screens for the last 30 minutes.',
    'sort_order': 3,
    'is_active': true,
  },
];

const _wisdom = <JsonMap>[
  {
    'id': 'wis-1',
    'quote': 'We suffer more often in imagination than in reality.',
    'author': 'Seneca',
    'content': 'Most fear is rehearsal. Act before the story grows.',
    'action_today': 'Do the one task you have been avoiding before noon.',
    'is_active': true,
  },
  {
    'id': 'wis-2',
    'quote':
        'You have power over your mind, not outside events. Realize this, '
        'and you will find strength.',
    'author': 'Marcus Aurelius',
    'content': 'Control the input you can control: effort and attitude.',
    'action_today': 'Write down three things you control today.',
    'is_active': true,
  },
  {
    'id': 'wis-3',
    'quote': 'Discipline equals freedom.',
    'author': 'Jocko Willink',
    'content': 'Structure removes daily negotiation with yourself.',
    'action_today': 'Set tomorrow’s wake-up time and keep it.',
    'is_active': true,
  },
  {
    'id': 'wis-4',
    'quote': 'He who has a why to live can bear almost any how.',
    'author': 'Friedrich Nietzsche',
    'content': 'Purpose makes hard training feel like progress.',
    'action_today': 'Write one sentence about why you started.',
    'is_active': true,
  },
  {
    'id': 'wis-5',
    'quote':
        'First say to yourself what you would be; then do what you have '
        'to do.',
    'author': 'Epictetus',
    'content': 'Identity first, then habits that match it.',
    'action_today': 'Finish today’s workout before checking social media.',
    'is_active': true,
  },
  {
    'id': 'wis-6',
    'quote':
        'The best time to plant a tree was 20 years ago. The second best '
        'time is now.',
    'author': 'Proverb',
    'content': 'Starting late beats never starting.',
    'action_today': 'Book the appointment you keep postponing.',
    'is_active': true,
  },
  {
    'id': 'wis-7',
    'quote': 'Comfort is the enemy of progress.',
    'author': 'P. T. Barnum',
    'content': 'Growth sits just past the point where it gets uncomfortable.',
    'action_today': 'Take a cold shower for the last 60 seconds.',
    'is_active': true,
  },
];

const _mentors = <JsonMap>[
  {
    'id': 'mentor-1',
    'name': 'Marcus Aurelius',
    'title': 'Stoic emperor · self-mastery',
    'avatar_emoji': '🏛️',
    'is_active': true,
  },
  {
    'id': 'mentor-2',
    'name': 'Coach Malik',
    'title': 'Strength coach · 12 years',
    'avatar_emoji': '🏋️',
    'is_active': true,
  },
  {
    'id': 'mentor-3',
    'name': 'Dr. Laila Farouk',
    'title': 'Sports nutritionist',
    'avatar_emoji': '🥗',
    'is_active': true,
  },
];

/// Product pages checked with curl (HTTP 200) on 2026-12-03. No prices:
/// they change, so the app links to the product page instead.
const _supplements = <JsonMap>[
  {
    'id': 'sup-1',
    'name': 'Creatine Monohydrate',
    'brand': 'Any third-party tested brand',
    'dose_text': '5 g daily',
    'best_time': 'Any time, with water',
    'what_it_does':
        'Raises strength and power output; the most researched '
        'sports supplement.',
    'category': 'Performance',
    'goal_tags': ['Energy', 'Recovery'],
    'required_plan': 'trial',
    'buy_link': 'https://www.thorne.com/products/dp/creatine',
    'link_label': 'Example product: Thorne Creatine',
    'sort_order': 1,
  },
  {
    'id': 'sup-2',
    'name': 'Vitamin D3',
    'brand': 'Any third-party tested brand',
    'dose_text': '1000–2000 IU daily',
    'best_time': 'Morning, with a meal containing fat',
    'what_it_does':
        'Supports bone health, immunity and normal testosterone '
        'levels when you are deficient.',
    'category': 'Hormones',
    'goal_tags': ['Testosterone', 'Energy'],
    'required_plan': 'trial',
    'buy_link': 'https://www.thorne.com/products/dp/d-1000-vitamin-d-capsule',
    'link_label': 'Example product: Thorne Vitamin D-1,000',
    'sort_order': 2,
  },
  {
    'id': 'sup-3',
    'name': 'Magnesium Glycinate',
    'brand': 'Any third-party tested brand',
    'dose_text': '200–400 mg',
    'best_time': '1 hour before bed',
    'what_it_does': 'Helps relaxation and sleep quality.',
    'category': 'Sleep',
    'goal_tags': ['Sleep', 'Recovery'],
    'required_plan': 'trial',
    'buy_link': 'https://www.thorne.com/products/dp/magnesium-bisglycinate',
    'link_label': 'Example product: Thorne Magnesium Bisglycinate',
    'sort_order': 3,
  },
  {
    'id': 'sup-4',
    'name': 'Omega-3 Fish Oil',
    'brand': 'Any third-party tested brand',
    'dose_text': '1–2 g EPA+DHA',
    'best_time': 'With a meal',
    'what_it_does': 'Supports heart, joint and skin health.',
    'category': 'Health',
    'goal_tags': ['Skin', 'Recovery', 'Focus'],
    'required_plan': 'grind',
    'buy_link': 'https://www.thorne.com/products/dp/super-epa',
    'link_label': 'Example product: Thorne Super EPA',
    'sort_order': 4,
  },
  {
    'id': 'sup-5',
    'name': 'Zinc',
    'brand': 'Any third-party tested brand',
    'dose_text': '15–25 mg',
    'best_time': 'Evening, with food',
    'what_it_does':
        'Supports immunity, skin and testosterone when intake is '
        'low.',
    'category': 'Hormones',
    'goal_tags': ['Testosterone', 'Skin', 'Sexual Health'],
    'required_plan': 'grind',
    'buy_link': 'https://www.thorne.com/products/dp/zinc-picolinate',
    'link_label': 'Example product: Thorne Zinc Picolinate 15 mg',
    'sort_order': 5,
  },
  {
    'id': 'sup-6',
    'name': 'Caffeine + L-Theanine',
    'brand': 'Any third-party tested brand',
    'dose_text': '100 mg + 200 mg',
    'best_time': 'Morning or pre-workout',
    'what_it_does': 'Smooth focus and energy without the crash.',
    'category': 'Focus',
    'goal_tags': ['Focus', 'Energy'],
    'required_plan': 'alpha',
    'buy_link': 'https://www.thorne.com/products/dp/theanine',
    'link_label': 'Example product: Thorne Theanine (pair with your coffee)',
    'sort_order': 6,
  },
  {
    'id': 'sup-7',
    'name': 'Mastic Gum',
    'brand': 'Chios mastic',
    'dose_text': '1–2 pieces, 20 minutes',
    'best_time': 'Afternoon',
    'what_it_does': 'Very hard gum used for jaw-muscle chewing work.',
    'category': 'Jawline',
    'goal_tags': ['Jawline'],
    'required_plan': 'trial',
    'buy_link': 'https://gummastic.gr/en/products/chiosmastiha',
    'link_label': 'Chios Gum Mastic Growers Association',
    'sort_order': 7,
  },
];

/// Book pages (author, publisher or a free public-domain edition) checked
/// with curl (HTTP 200) on 2026-12-03.
const _books = <JsonMap>[
  {
    'id': 'book-1',
    'title': 'Atomic Habits',
    'author': 'James Clear',
    'description':
        'Tiny changes, remarkable results: a practical system for '
        'building good habits and breaking bad ones.',
    'key_lessons': [
      'Focus on systems, not goals',
      'Make good habits obvious, attractive, easy and satisfying',
      'Every action is a vote for the person you want to become',
    ],
    'buy_link': 'https://jamesclear.com/atomic-habits',
    'cover_url': '',
    'sort_order': 1,
    'is_active': true,
  },
  {
    'id': 'book-2',
    'title': 'Meditations',
    'author': 'Marcus Aurelius',
    'description':
        'Private notes of a Roman emperor on duty, discipline and '
        'staying calm under pressure.',
    'key_lessons': [
      'Focus only on what you control',
      'Obstacles are the way forward',
      'Do every act as if it were your last',
    ],
    'buy_link': 'https://standardebooks.org/ebooks/marcus-aurelius/meditations/george-long',
    'cover_url': '',
    'sort_order': 2,
    'is_active': true,
  },
  {
    'id': 'book-3',
    'title': 'Can’t Hurt Me',
    'author': 'David Goggins',
    'description':
        'A memoir about mental toughness and pushing past '
        'self-imposed limits.',
    'key_lessons': [
      'The 40% rule: you have more in the tank',
      'Build a “cookie jar” of past wins',
      'Callus your mind through voluntary hardship',
    ],
    'buy_link': 'https://davidgoggins.com/book/',
    'cover_url': '',
    'sort_order': 3,
    'is_active': true,
  },
  {
    'id': 'book-4',
    'title': 'Deep Work',
    'author': 'Cal Newport',
    'description': 'Rules for focused success in a distracted world.',
    'key_lessons': [
      'Schedule deep work blocks',
      'Embrace boredom instead of reaching for the phone',
      'Drain the shallows',
    ],
    'buy_link': 'https://calnewport.com/deep-work-rules-for-focused-success-in-a-distracted-world/',
    'cover_url': '',
    'sort_order': 4,
    'is_active': true,
  },
  {
    'id': 'book-5',
    'title': 'The Obstacle Is the Way',
    'author': 'Ryan Holiday',
    'description':
        'Stoic lessons on turning setbacks into fuel, with stories of '
        'people who did exactly that.',
    'key_lessons': [
      'Control your perception before you react',
      'Act with persistence, one step at a time',
      'Accept what you cannot change and use it',
    ],
    'buy_link': 'https://ryanholiday.net/the-obstacle-is-the-way-book-trailer-book-signings/',
    'cover_url': '',
    'sort_order': 5,
    'is_active': true,
  },
];

/// YouTube IDs verified with YouTube oEmbed on 2026-12-03.
const _videos = <JsonMap>[
  {
    'id': 'video-1',
    'kind': 'video',
    'title': 'Mewing, the quiet version',
    'creator': 'Dr. Mike Mew',
    'description': "Dr. Mike Mew's beginner guide to correct tongue posture.",
    'youtube_id': '3Z_Fp9lGrGY',
    'sort_order': 1,
    'is_active': true,
  },
  {
    'id': 'video-2',
    'kind': 'video',
    'title': 'The perfect push-up',
    'creator': 'Calisthenicmovement',
    'description': 'Hand position, body line and tempo for clean push-ups.',
    'youtube_id': 'IODxDxX7oi4',
    'sort_order': 2,
    'is_active': true,
  },
  {
    'id': 'video-3',
    'kind': 'video',
    'title': 'Chin tucks for forward head posture',
    'creator': 'PostureFlow',
    'description':
        'How to do chin tucks correctly to fix forward head position.',
    'youtube_id': 'gIBoxQ6AlS0',
    'sort_order': 3,
    'is_active': true,
  },
  {
    'id': 'podcast-1',
    'kind': 'podcast',
    'title': 'Master your sleep',
    'creator': 'Huberman Lab',
    'description':
        'What makes you sleepy or alert, and simple tools for better sleep: '
        'morning light, caffeine timing, temperature.',
    'youtube_id': 'nm1TxQj9IsQ',
    'source_url': 'https://www.hubermanlab.com/episode/master-your-sleep-and-be-more-alert-when-awake',
    'sort_order': 10,
    'is_active': true,
  },
  {
    'id': 'podcast-2',
    'kind': 'podcast',
    'title': 'Controlling your dopamine',
    'creator': 'Huberman Lab',
    'description':
        'How dopamine drives motivation, why constant cheap rewards flatten '
        'it, and how to rebuild drive. Useful for a NoFap streak.',
    'youtube_id': 'QmOF0crdyRU',
    'source_url': '',
    'sort_order': 11,
    'is_active': true,
  },
  {
    'id': 'podcast-3',
    'kind': 'podcast',
    'title': 'Deliberate cold exposure',
    'creator': 'Huberman Lab',
    'description':
        'The science of cold showers and ice baths: how long, how cold, and '
        'what it does for mood and focus.',
    'youtube_id': 'pq6WHJzOkno',
    'source_url': '',
    'sort_order': 12,
    'is_active': true,
  },
  {
    'id': 'podcast-4',
    'kind': 'podcast',
    'title': '"Good"',
    'creator': 'Jocko Podcast',
    'description':
        'Jocko Willink on turning every setback into the next move. Three '
        'minutes to replay when you want to quit.',
    'youtube_id': 'IdTMDpizis8',
    'source_url': 'https://www.jockopodcast.com/',
    'sort_order': 13,
    'is_active': true,
  },
];
