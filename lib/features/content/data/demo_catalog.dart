import 'package:maxx/core/network/json_read.dart';

/// Seeded rows for local mode. Remote mode ignores these when Supabase returns data.
/// No secrets. Public video ids only.
abstract final class DemoCatalog {
  static List<JsonMap> programs(String category) {
    return _programs.where((row) => row['category'] == category).toList();
  }

  static List<JsonMap> exercisesFor(List<String> programIds) {
    return _exercises
        .where((row) => programIds.contains(row['program_id']))
        .toList();
  }

  static List<JsonMap> guides(String table) {
    return switch (table) {
      'nutrition_guides' => _nutrition,
      'looksmaxx_guides' => _looks,
      'library_books' => _books,
      'library_videos' => _videos,
      _ => const [],
    };
  }

  static JsonMap wisdomFor(String day) {
    return {..._wisdom, 'card_date': day};
  }

  static List<JsonMap> recentWisdom() => [_wisdom, _wisdomOlder];

  static List<JsonMap> mentors() => _mentors;

  static JsonMap dailyMissions(String userId, String day) {
    return {
      'id': 'demo-missions',
      'user_id': userId,
      'mission_date': day,
      'tasks': [
        {
          'id': '1',
          'title': 'Complete a workout',
          'xp': 40,
          'completed': false,
        },
        {'id': '2', 'title': 'Daily meditation', 'xp': 30, 'completed': true},
        {'id': '3', 'title': 'Log supplements', 'xp': 30, 'completed': false},
      ],
    };
  }

  static List<JsonMap> streaks() => [
    {'streak_type': 'daily', 'current_streak': 12},
  ];

  static int workoutCount() => 18;

  static List<JsonMap> badges() => [
    {'id': 'b1', 'name': 'First session'},
    {'id': 'b2', 'name': 'Seven-day streak'},
  ];

  static List<JsonMap> posts({required bool oldest}) {
    final rows = [..._posts];
    if (oldest) return rows.reversed.toList();
    return rows;
  }

  static List<JsonMap> catalog() => _supplements;

  static List<JsonMap> stackForGoals(List<String> goals) {
    final matched = _supplements
        .where((row) {
          final tags = row['goal_tags'];
          if (tags is! List) return false;
          return tags.any(goals.contains);
        })
        .take(4);
    final rows = matched.toList();
    if (rows.isNotEmpty) return rows;
    return _supplements.take(3).toList();
  }

  static JsonMap? book(String id) {
    for (final row in _books) {
      if (row['id'] == id) return row;
    }
    return null;
  }

  static JsonMap? video(String id) {
    for (final row in _videos) {
      if (row['id'] == id) return row;
    }
    return null;
  }

  static List<JsonMap> favorites() => const [
    {
      'id': 'fav-1',
      'item_type': 'book',
      'item_title': 'The Daily Protocol',
      'item_subtitle': 'MAXX Doctrine',
    },
    {
      'id': 'fav-2',
      'item_type': 'exercise',
      'item_title': 'Mewing Fundamentals',
      'item_subtitle': 'Jaw & Face',
    },
  ];

  static List<JsonMap> adminUsers() => const [
    {
      'id': 'demo-user',
      'full_name': 'Ziad Sabry',
      'username': 'ziad',
      'email': 'demo@maxx.app',
      'plan': 'alpha',
      'role': 'admin',
      'banned': false,
      'xp': 860,
    },
    {
      'id': 'user-2',
      'full_name': 'Adam Cole',
      'username': 'adam',
      'email': 'adam@maxx.app',
      'plan': 'grind',
      'role': 'user',
      'banned': false,
      'xp': 220,
    },
  ];

  static List<JsonMap> preview(String table) {
    final rows = switch (table) {
      'training_programs' => _programs,
      'exercises' => _exercises,
      'library_videos' => _videos,
      'library_books' => _books,
      'supplement_catalog' => _supplements,
      'wisdom_cards' => <JsonMap>[_wisdom, _wisdomOlder],
      'looksmaxx_guides' => _looks,
      'nutrition_guides' => _nutrition,
      _ => const <JsonMap>[],
    };
    return [
      for (final row in rows) {...row},
    ];
  }

  static int count(String table) {
    return switch (table) {
      'profiles' => 128,
      'community_posts' => _posts.length,
      'training_programs' => _programs.length,
      'exercises' => _exercises.length,
      'library_books' => _books.length,
      'library_videos' => _videos.length,
      'supplement_catalog' => _supplements.length,
      _ => 4,
    };
  }

  static List<JsonMap> adminLogs() => const [
    {
      'id': 'log-1',
      'action': 'grant_plan',
      'detail': 'Demo log · Alpha granted to adam',
      'created_at': '2026-12-01T09:00:00Z',
    },
  ];

  static const _programs = <JsonMap>[
    {
      'id': 'prog-jaw',
      'category': 'jaw_face',
      'title': 'Jaw & Face',
      'subtitle': 'Tongue posture and jaw control',
      'required_plan': 'trial',
      'unlock_level': 0,
      'sort_order': 1,
    },
    {
      'id': 'prog-body',
      'category': 'body',
      'title': 'Body Basics',
      'subtitle': 'Push, pull, and a daily walk',
      'required_plan': 'trial',
      'unlock_level': 0,
      'sort_order': 1,
    },
    {
      'id': 'prog-posture',
      'category': 'posture',
      'title': 'Posture Reset',
      'subtitle': 'Chin tuck and wall stand',
      'required_plan': 'grind',
      'unlock_level': 0,
      'sort_order': 1,
    },
  ];

  static const _exercises = <JsonMap>[
    {
      'id': 'ex-mew',
      'program_id': 'prog-jaw',
      'name': 'Mewing Fundamentals',
      'sets': 3,
      'xp_reward': 40,
      'rest_seconds': 30,
      'hold_seconds': 45,
      'youtube_id': '3Z_Fp9lGrGY',
      'coach_note': 'Suction, not a hard push.',
    },
    {
      'id': 'ex-push',
      'program_id': 'prog-body',
      'name': 'Push ups',
      'sets': 3,
      'xp_reward': 30,
      'rest_seconds': 45,
      'youtube_id': 'IODxDxX7oi4',
    },
    {
      'id': 'ex-chin',
      'program_id': 'prog-posture',
      'name': 'Chin tuck',
      'sets': 3,
      'xp_reward': 25,
      'rest_seconds': 20,
      'youtube_id': 'gIBoxQ6AlS0',
    },
  ];

  static const _nutrition = <JsonMap>[
    {
      'id': 'nut-1',
      'title': 'Protein at each meal',
      'subtitle': 'Anchor the plate',
      'body_text': 'Eggs, fish, meat, or yogurt. Then vegetables. Then a slow carb if you trained.',
      'is_active': true,
    },
  ];

  static const _looks = <JsonMap>[
    {
      'id': 'look-1',
      'title': 'Skin, sleep, sunlight',
      'subtitle': 'The boring trio',
      'content': 'Wash your face, sleep before midnight, and get morning light. Do that for thirty days before buying a new product.',
      'is_active': true,
    },
  ];

  static const _books = <JsonMap>[
    {
      'id': 'book-1',
      'title': 'The Daily Protocol',
      'author': 'MAXX Doctrine',
      'description': 'A short field manual: train, eat, speak, and sleep in the same order every day.',
      'key_lessons': [
        'One hard set before noon',
        'No phone for the first hour',
        'Write the day down at night',
      ],
      'is_active': true,
    },
  ];

  static const _videos = <JsonMap>[
    {
      'id': 'video-1',
      'title': 'Mewing, the quiet version',
      'creator': 'Dr. Mike Mew',
      'description': 'A beginner walkthrough of tongue posture. Open it on YouTube if the embed fails.',
      'youtube_id': '3Z_Fp9lGrGY',
      'is_active': true,
    },
  ];

  static const _wisdom = <String, Object?>{
    'id': 'wisdom-today',
    'quote':
        'Discipline is choosing what you want most over what you want now.',
    'author': 'MAXX Doctrine',
    'action_today': 'Do the first set before you open a feed.',
    'content': 'One kept promise beats a perfect plan.',
  };

  static const _wisdomOlder = <String, Object?>{
    'id': 'wisdom-older',
    'quote': 'Stand up straight. The day starts in the spine.',
    'author': 'The Captain',
    'card_date': '2026-12-01',
  };

  static const _mentors = <JsonMap>[
    {
      'id': 'mentor-1',
      'name': 'The Captain',
      'title': 'Training',
      'avatar_emoji': '⚓',
    },
  ];

  static const _posts = <JsonMap>[
    {
      'id': 'post-1',
      'anon_display_name': 'Alpha_1842',
      'content':
          'Finished the jaw set on a walk. Nobody noticed. That was the point.',
      'post_type': 'win',
      'respect_count': 6,
      'is_flagged': false,
    },
    {
      'id': 'post-2',
      'anon_display_name': 'Alpha_2201',
      'content': 'Day 12 of sleeping before midnight. The morning is quieter.',
      'post_type': 'milestone',
      'respect_count': 11,
      'is_flagged': false,
    },
  ];

  static const _supplements = <JsonMap>[
    {
      'id': 'sup-zinc',
      'name': 'Zinc',
      'brand': 'MAXX',
      'what_it_does': 'Mineral support for recovery and skin.',
      'dose_text': '30mg',
      'best_time': 'With dinner',
      'required_plan': 'trial',
      'category': 'Sleep',
      'goal_tags': ['Sleep', 'Skin'],
      'sort_order': 1,
    },
    {
      'id': 'sup-mag',
      'name': 'Magnesium glycinate',
      'brand': 'MAXX',
      'what_it_does': 'Evening calm and sleep quality.',
      'dose_text': '200mg',
      'best_time': 'Night',
      'required_plan': 'trial',
      'category': 'Sleep',
      'goal_tags': ['Sleep', 'Recovery'],
      'sort_order': 2,
    },
    {
      'id': 'sup-d',
      'name': 'Vitamin D3',
      'brand': 'MAXX',
      'what_it_does': 'Use with morning light, not instead of it.',
      'dose_text': '2000 IU',
      'best_time': 'Morning',
      'required_plan': 'grind',
      'category': 'General',
      'goal_tags': ['Energy', 'Testosterone'],
      'sort_order': 3,
    },
    {
      'id': 'sup-creatine',
      'name': 'Creatine',
      'brand': 'MAXX',
      'what_it_does': 'Daily 5g for training output.',
      'dose_text': '5g',
      'best_time': 'Any time',
      'required_plan': 'trial',
      'category': 'Recovery',
      'goal_tags': ['Energy', 'Recovery'],
      'sort_order': 4,
    },
  ];
}
