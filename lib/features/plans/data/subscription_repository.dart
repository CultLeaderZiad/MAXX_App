import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_repository.g.dart';

/// Writes trial and plan state. Today it stores the fields on the user's
/// profile (`plan`, `subscription_status`, `trial_start`, `trial_end`)
/// through [AuthRepository], so it works in demo mode and maps one-to-one
/// to the Supabase `profiles` columns or a Firestore `users/{uid}` doc.
///
/// In production these writes belong on the server: a callable function
/// starts the trial, and the payment provider's webhook sets an active
/// plan. See docs/PAYMENTS.md.
abstract interface class SubscriptionRepository {
  /// Starts the free trial of [tier]. Returns an error message or
  /// `null`. A user gets one trial: if one was already started, it fails.
  Future<String?> startTrial({
    required String userId,
    required PlanTier tier,
    required DateTime now,
    required bool trialUsed,
  });

  /// Demo builds only: marks [tier] active on this device. No payment.
  Future<String?> activateDemoPlan({
    required String userId,
    required PlanTier tier,
    required DateTime now,
  });
}

class ProfileSubscriptionRepository implements SubscriptionRepository {
  const ProfileSubscriptionRepository(this._auth, {required this.demo});

  final AuthRepository _auth;
  final bool demo;

  @override
  Future<String?> startTrial({
    required String userId,
    required PlanTier tier,
    required DateTime now,
    required bool trialUsed,
  }) {
    if (trialUsed) {
      return Future.value(
        'Your free trial was already used. Choose a plan at checkout.',
      );
    }
    final start = now.toUtc();
    return _auth.updateProfile(userId, {
      'plan': tier.name,
      'subscription_status': SubscriptionStatus.trialing,
      'trial_start': start.toIso8601String(),
      'trial_end': start.add(trialLength).toIso8601String(),
    });
  }

  @override
  Future<String?> activateDemoPlan({
    required String userId,
    required PlanTier tier,
    required DateTime now,
  }) {
    if (!demo) {
      return Future.value(
        'Plans are activated by the payment provider, not by the app.',
      );
    }
    return _auth.updateProfile(userId, {
      'plan': tier.name,
      'subscription_status': SubscriptionStatus.active,
      'plan_source': PlanSource.demo,
      'plan_activated_at': now.toUtc().toIso8601String(),
    });
  }
}

@Riverpod(keepAlive: true)
SubscriptionRepository subscriptionRepository(Ref ref) =>
    ProfileSubscriptionRepository(
      ref.watch(authRepositoryProvider),
      demo: !ref.watch(remoteModeProvider),
    );
