import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/plans/domain/plan_config.dart';

/// Paid tiers, lowest first. The highest tier unlocks every [Feature].
enum PlanTier {
  grind('GRIND'),
  alpha('ALPHA'),
  sigma('SIGMA');

  const PlanTier(this.label);

  final String label;

  static PlanTier get top => PlanTier.values.last;

  /// Reads a stored plan key. Returns `null` for "no plan" values.
  static PlanTier? tryParse(String? value) {
    for (final tier in values) {
      if (tier.name == value?.toLowerCase()) return tier;
    }
    return null;
  }

  /// Tier needed for a content row's `required_plan`. Legacy `trial` and
  /// `free` mean "any active plan", so they map to the lowest tier.
  static PlanTier required(String? value) => tryParse(value) ?? PlanTier.grind;

  bool includes(PlanTier other) => index >= other.index;
}

/// Every gated feature and the lowest tier that unlocks it. This is the
/// single place that decides who gets what; plan cards, locked screens and
/// the router all read it.
enum Feature {
  homeWorkouts('Home workout programs, no gym needed', PlanTier.grind),
  calculators('Body calculators by weight and goal', PlanTier.grind),
  tracking('Streak and NoFap tracker', PlanTier.grind),
  dailyWisdom('Daily wisdom and missions', PlanTier.grind),
  books('Mind library: books', PlanTier.grind),
  fullLibrary('Full mind library: videos and podcasts', PlanTier.alpha),
  confidenceModules('Confidence modules', PlanTier.alpha),
  supplementGuide('Supplement guide', PlanTier.alpha),
  stackBuilder('Supplement stack builder', PlanTier.sigma),
  premiumPrograms('All premium programs and early access', PlanTier.sigma);

  const Feature(this.label, this.minimumTier);

  final String label;
  final PlanTier minimumTier;

  /// Features a tier includes, in display order.
  static List<Feature> includedIn(PlanTier tier) => [
    for (final feature in values)
      if (tier.includes(feature.minimumTier)) feature,
  ];

  /// Features a tier does not include.
  static List<Feature> missingFrom(PlanTier tier) => [
    for (final feature in values)
      if (!tier.includes(feature.minimumTier)) feature,
  ];
}

/// Values of the profile's `subscription_status`. The server owns this
/// field in production; see docs/PAYMENTS.md.
abstract final class SubscriptionStatus {
  static const none = 'none';
  static const trialing = 'trialing';
  static const active = 'active';
  static const expired = 'expired';
}

/// Values of the profile's `plan_source`.
abstract final class PlanSource {
  /// Set by the demo checkout. Never trusted by a real backend.
  static const demo = 'demo';
}

enum AccessState {
  /// Signed up but never picked a plan.
  none,

  /// Inside the free trial of the chosen plan.
  trialing,

  /// Paid plan (or demo activation in demo builds).
  active,

  /// Trial over and no active plan.
  expired,
}

/// Length of the free trial that starts when a user picks a plan.
const trialLength = Duration(days: PlanConfig.trialDays);

/// What a user can open right now, worked out from the profile and the
/// clock. Pure, so trial expiry is unit-tested with any `now`.
class Entitlement {
  const Entitlement._({
    required this.state,
    required this.chosenTier,
    required this.isAdmin,
    this.trialEnd,
    this.now,
  });

  factory Entitlement.of(Profile? profile, DateTime now) {
    final chosen = PlanTier.tryParse(profile?.plan);
    final trialEnd = DateTime.tryParse(profile?.trialEnd ?? '');
    final status = profile?.subscriptionStatus;
    final AccessState state;
    if (status == SubscriptionStatus.expired) {
      state = AccessState.expired;
    } else if (chosen != null && status == SubscriptionStatus.active) {
      state = AccessState.active;
    } else if (chosen != null && trialEnd != null && now.isBefore(trialEnd)) {
      state = AccessState.trialing;
    } else if (trialEnd != null) {
      state = AccessState.expired;
    } else {
      state = AccessState.none;
    }
    return Entitlement._(
      state: state,
      chosenTier: chosen,
      isAdmin: profile?.isAdmin ?? false,
      trialEnd: trialEnd,
      now: now,
    );
  }

  final AccessState state;

  /// The plan the user picked (kept after the trial ends, to pre-select it
  /// at checkout).
  final PlanTier? chosenTier;
  final bool isAdmin;
  final DateTime? trialEnd;
  final DateTime? now;

  /// The tier in force right now, or `null` when nothing is unlocked.
  /// Admins get the top tier.
  PlanTier? get tier {
    if (isAdmin) return PlanTier.top;
    return switch (state) {
      AccessState.trialing || AccessState.active => chosenTier,
      AccessState.none || AccessState.expired => null,
    };
  }

  bool get isTrialing => state == AccessState.trialing && !isAdmin;

  /// True when the user must choose (or pay for) a plan before using the
  /// app's features.
  bool get needsPlan => tier == null;

  bool can(Feature feature) => tier?.includes(feature.minimumTier) ?? false;

  /// Access to a content row tagged with `required_plan`.
  bool canOpen(String? requiredPlan) =>
      tier?.includes(PlanTier.required(requiredPlan)) ?? false;

  /// Time left in the trial; zero once it is over, `null` when not trialing.
  Duration? get trialRemaining {
    final end = trialEnd;
    final at = now;
    if (!isTrialing || end == null || at == null) return null;
    final left = end.difference(at);
    return left.isNegative ? Duration.zero : left;
  }

  /// Message for the upgrade prompt when [required] is out of reach.
  String upgradeMessage(PlanTier required) => switch (state) {
    AccessState.expired =>
      'Your free trial has ended. Choose a plan to keep going.',
    AccessState.none =>
      'Pick a plan to start your ${PlanConfig.trialDays}-day free trial.',
    _ => 'This is part of ${required.label}. Upgrade to unlock it.',
  };
}

/// "6d 23h" style label for a remaining duration.
String countdownLabel(Duration left) {
  final days = left.inDays;
  final hours = left.inHours % 24;
  if (days > 0) return '${days}d ${hours}h';
  final minutes = left.inMinutes % 60;
  return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
}
