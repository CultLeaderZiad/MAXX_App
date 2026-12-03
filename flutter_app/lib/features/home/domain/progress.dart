class RankTier {
  const RankTier({
    required this.name,
    required this.minXp,
    required this.nextName,
    required this.nextXp,
  });

  final String name;
  final int minXp;
  final String nextName;
  final int nextXp;
}

class RankView {
  const RankView({
    required this.name,
    required this.nextName,
    required this.progress,
    required this.currentMin,
    required this.nextXp,
  });

  final String name;
  final String nextName;
  final double progress;
  final int currentMin;
  final int nextXp;
}

/// Home screen thresholds from `(tabs)/index.tsx`.
const homeRankTiers = <RankTier>[
  RankTier(name: 'Beginner', minXp: 0, nextName: 'Intermediate', nextXp: 500),
  RankTier(
    name: 'Intermediate',
    minXp: 500,
    nextName: 'Pro',
    nextXp: 1500,
  ),
  RankTier(name: 'Pro', minXp: 1500, nextName: 'World Class', nextXp: 5000),
  RankTier(name: 'World Class', minXp: 5000, nextName: 'MAX', nextXp: 5000),
];

/// Profile screen thresholds from `(tabs)/profile.tsx`.
const profileRankTiers = <RankTier>[
  RankTier(
    name: 'Beginner',
    minXp: 0,
    nextName: 'Intermediate',
    nextXp: 1000,
  ),
  RankTier(
    name: 'Intermediate',
    minXp: 1000,
    nextName: 'Pro',
    nextXp: 3000,
  ),
  RankTier(name: 'Pro', minXp: 3000, nextName: 'World Class', nextXp: 6000),
  RankTier(name: 'World Class', minXp: 6000, nextName: 'MAX', nextXp: 10000),
];

RankView rankAt(int xp, List<RankTier> tiers) {
  var tier = tiers.first;
  for (final candidate in tiers) {
    if (xp >= candidate.minXp) tier = candidate;
  }
  final span = tier.nextXp - tier.minXp;
  var progress = span <= 0 ? 1.0 : (xp - tier.minXp) / span;
  if (progress < 0) progress = 0;
  if (progress > 1) progress = 1;
  return RankView(
    name: tier.name,
    nextName: tier.nextName,
    progress: progress,
    currentMin: tier.minXp,
    nextXp: tier.nextXp,
  );
}

class TrialClock {
  const TrialClock({
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  factory TrialClock.remaining({
    DateTime? trialEnd,
    DateTime? createdAt,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final end = trialEnd ?? createdAt?.add(const Duration(days: 7));
    if (end == null) {
      return const TrialClock(days: 0, hours: 0, minutes: 0, seconds: 0);
    }
    final diff = end.difference(clock).inMilliseconds;
    if (diff < 0) {
      return const TrialClock(days: 0, hours: 0, minutes: 0, seconds: 0);
    }
    final days = diff ~/ 86400000;
    final hours = (diff ~/ 3600000) % 24;
    final minutes = (diff ~/ 60000) % 60;
    final seconds = (diff ~/ 1000) % 60;
    return TrialClock(
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );
  }

  final int days;
  final int hours;
  final int minutes;
  final int seconds;

  String get hoursLabel => hours.toString().padLeft(2, '0');
  String get minutesLabel => minutes.toString().padLeft(2, '0');
  String get secondsLabel => seconds.toString().padLeft(2, '0');
}

int trialDaysLeft({DateTime? trialEnd, DateTime? createdAt, DateTime? now}) {
  final clock = now ?? DateTime.now();
  final end = trialEnd ?? createdAt?.add(const Duration(days: 7));
  if (end == null) return 0;
  final diff = end.difference(clock).inMilliseconds;
  if (diff <= 0) return 0;
  return (diff / 86400000).ceil();
}
