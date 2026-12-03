import 'package:maxx/features/auth/domain/profile.dart';

/// Plan hierarchy used by `frontend/hooks/usePlan.ts`.
///
/// Unknown feature keys resolve to level 0, matching the Expo hook
/// (`planHierarchy[requiredPlan] || 0`).
class PlanGate {
  const PlanGate(this.profile);

  static const hierarchy = <String, int>{
    'trial': 0,
    'free': 0,
    'grind': 1,
    'alpha': 2,
    'sigma': 3,
  };

  final Profile? profile;

  bool get isInTrial {
    final end = profile?.trialEnd;
    if (end == null || end.isEmpty) return false;
    final parsed = DateTime.tryParse(end);
    if (parsed == null) return false;
    return parsed.isAfter(DateTime.now());
  }

  bool get hasActiveSubscription => profile?.subscriptionStatus == 'active';

  bool get isPremium => hasActiveSubscription || isInTrial;

  String get selectedPlan => profile?.plan ?? 'trial';

  String get effectivePlan {
    if (isInTrial) return selectedPlan;
    if (hasActiveSubscription) return selectedPlan;
    return 'trial';
  }

  bool get trialExpired =>
      !isInTrial && !hasActiveSubscription && profile?.trialEnd != null;

  int get trialDaysRemaining {
    final end = profile?.trialEnd;
    if (end == null || end.isEmpty) return 7;
    final parsed = DateTime.tryParse(end);
    if (parsed == null) return 7;
    final diff = parsed.difference(DateTime.now());
    final days = (diff.inMilliseconds / 86400000).ceil();
    if (days < 0) return 0;
    return days;
  }

  int levelOf(String plan) => hierarchy[plan] ?? 0;

  bool canAccess(String requiredPlan) {
    final current = profile;
    if (current == null) return false;
    if (current.role == 'admin') return true;
    if (isPremium) {
      return levelOf(effectivePlan) >= levelOf(requiredPlan);
    }
    return levelOf(requiredPlan) == 0;
  }

  /// Same messages the Expo hook emits through `showPremiumModal`.
  String? gateMessage(String requiredPlan) {
    if (trialExpired) {
      return 'Your free trial has ended. Upgrade to continue.';
    }
    if (!canAccess(requiredPlan)) {
      return 'This is a premium feature. Upgrade to unlock.';
    }
    return null;
  }
}
