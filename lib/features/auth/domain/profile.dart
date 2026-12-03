import 'package:maxx/core/network/json_read.dart';

/// Profile row from Supabase `profiles`, plus the fields the Expo client reads.
class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    this.role = 'user',
    this.avatarUrl,
    this.phone,
    this.dateOfBirth,
    this.onboardingCompleted = false,
    this.xp = 0,
    this.powerLevel = 0,
    this.plan,
    this.subscriptionStatus,
    this.trialEnd,
    this.trialStart,
    this.banned = false,
    this.username,
    this.bio,
    this.levelTitle,
    this.streakDays = 0,
    this.createdAt,
    this.heightCm,
    this.weightKg,
    this.sleepHours,
    this.activityLevel,
    this.age,
    this.gender,
    this.goals = const [],
    this.weakSpots = const [],
    this.rank,
    this.bodyType,
    this.playType,
    this.email,
  });

  factory Profile.fromJson(JsonMap json) {
    return Profile(
      id: readString(json, 'id'),
      fullName: readString(json, 'full_name', fallback: 'Brother'),
      role: readString(json, 'role', fallback: 'user'),
      avatarUrl: _nullable(json, 'avatar_url'),
      phone: _nullable(json, 'phone'),
      dateOfBirth: _nullable(json, 'date_of_birth'),
      onboardingCompleted: readBool(json, 'onboarding_completed'),
      xp: readInt(json, 'xp'),
      powerLevel: readInt(json, 'power_level'),
      plan: _nullable(json, 'plan'),
      subscriptionStatus: _nullable(json, 'subscription_status'),
      trialEnd: _nullable(json, 'trial_end'),
      trialStart: _nullable(json, 'trial_start'),
      banned: readBool(json, 'banned'),
      username: _nullable(json, 'username'),
      bio: _nullable(json, 'bio'),
      levelTitle: _nullable(json, 'level_title'),
      streakDays: readInt(json, 'streak_days'),
      createdAt: _nullable(json, 'created_at'),
      heightCm: json['height_cm'] == null ? null : readInt(json, 'height_cm'),
      weightKg: json['weight_kg'] == null
          ? null
          : readDouble(json, 'weight_kg'),
      sleepHours: json['sleep_hours'] == null
          ? null
          : readDouble(json, 'sleep_hours'),
      activityLevel: _nullable(json, 'activity_level'),
      age: json['age'] == null ? null : readInt(json, 'age'),
      gender: _nullable(json, 'gender'),
      goals: readStringList(json, 'goals'),
      weakSpots: readStringList(json, 'weak_spots'),
      rank: _nullable(json, 'rank'),
      bodyType: _nullable(json, 'body_type'),
      playType: _nullable(json, 'play_type'),
      email: _nullable(json, 'email'),
    );
  }

  final String id;
  final String fullName;
  final String role;
  final String? avatarUrl;
  final String? phone;
  final String? dateOfBirth;
  final bool onboardingCompleted;
  final int xp;
  final int powerLevel;
  final String? plan;
  final String? subscriptionStatus;
  final String? trialEnd;
  final String? trialStart;
  final bool banned;
  final String? username;
  final String? bio;
  final String? levelTitle;
  final int streakDays;
  final String? createdAt;
  final int? heightCm;
  final double? weightKg;
  final double? sleepHours;
  final String? activityLevel;
  final int? age;
  final String? gender;
  final List<String> goals;
  final List<String> weakSpots;
  final String? rank;
  final String? bodyType;
  final String? playType;
  final String? email;

  bool get isAdmin => role == UserRole.admin;

  String get displayName {
    if (username != null && username!.isNotEmpty) return username!;
    if (fullName.isNotEmpty) return fullName;
    return 'Brother';
  }

  Profile copyWith({
    String? fullName,
    String? avatarUrl,
    String? username,
    String? bio,
    int? xp,
    String? plan,
    String? subscriptionStatus,
    bool? onboardingCompleted,
    bool? banned,
  }) {
    return Profile(
      id: id,
      fullName: fullName ?? this.fullName,
      role: role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone,
      dateOfBirth: dateOfBirth,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      xp: xp ?? this.xp,
      powerLevel: powerLevel,
      plan: plan ?? this.plan,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      trialEnd: trialEnd,
      trialStart: trialStart,
      banned: banned ?? this.banned,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      levelTitle: levelTitle,
      streakDays: streakDays,
      createdAt: createdAt,
      heightCm: heightCm,
      weightKg: weightKg,
      sleepHours: sleepHours,
      activityLevel: activityLevel,
      age: age,
      gender: gender,
      goals: goals,
      weakSpots: weakSpots,
      rank: rank,
      bodyType: bodyType,
      playType: playType,
      email: email,
    );
  }

  static String? _nullable(JsonMap json, String key) {
    final value = json[key];
    if (value == null) return null;
    final text = '$value';
    return text.isEmpty ? null : text;
  }
}

class AuthSnapshot {
  const AuthSnapshot({
    this.userId,
    this.email,
    this.profile,
    this.loading = false,
    this.configured = false,
  });

  final String? userId;
  final String? email;
  final Profile? profile;
  final bool loading;
  final bool configured;

  bool get isSignedIn => userId != null;

  AuthSnapshot copyWith({
    String? userId,
    String? email,
    Profile? profile,
    bool? loading,
    bool clearProfile = false,
  }) {
    return AuthSnapshot(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      profile: clearProfile ? null : (profile ?? this.profile),
      loading: loading ?? this.loading,
      configured: configured,
    );
  }
}

/// Values of the profile's `role`. Server-owned in production.
abstract final class UserRole {
  static const user = 'user';
  static const admin = 'admin';
}
