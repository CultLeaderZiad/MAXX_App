import 'package:maxx/features/plans/domain/entitlements.dart';

/// Commercial plan settings in one place: prices, trial length, taglines.
///
/// Screens, docs and tests read prices from here; there are no price literals
/// anywhere else in `lib/`. These are display prices only. What a user is
/// charged is set in the payment provider (Whop, PayPal, the stores), and
/// access is granted by the server after the provider's webhook, never by
/// these values.
abstract final class PlanConfig {
  /// Length of the free trial that starts when a user picks a plan.
  static const trialDays = 7;

  static const currencySymbol = r'$';

  /// Billing period shown next to a price, for example "$35 / month".
  static const billingPeriod = 'month';

  /// The plan highlighted as "most popular".
  static const PlanTier popular = PlanTier.alpha;

  /// One offer per tier, lowest first. SIGMA is the top tier and unlocks
  /// everything (see `Feature` in `entitlements.dart`).
  static const offers = <PlanOffer>[
    PlanOffer(
      tier: PlanTier.grind,
      tagline: 'Build the base at home',
      priceCents: 999,
    ),
    PlanOffer(
      tier: PlanTier.alpha,
      tagline: 'Body and mind, together',
      priceCents: 1999,
    ),
    PlanOffer(
      tier: PlanTier.sigma,
      tagline: 'Everything unlocked',
      priceCents: 3500,
    ),
  ];

  static PlanOffer offerFor(PlanTier tier) =>
      offers.firstWhere((offer) => offer.tier == tier);
}

/// Name, tagline and monthly price of a plan.
class PlanOffer {
  const PlanOffer({
    required this.tier,
    required this.tagline,
    required this.priceCents,
  });

  final PlanTier tier;
  final String tagline;

  /// Monthly price in the smallest currency unit (cents).
  final int priceCents;

  String get key => tier.name;
  String get name => tier.label;
  bool get popular => tier == PlanConfig.popular;

  /// Display price: whole amounts drop the decimals (`$35`), others keep
  /// two (`$19.99`).
  String get price => formatPrice(priceCents);

  /// For example "$35 / month".
  String get pricePerPeriod => '$price / ${PlanConfig.billingPeriod}';
}

/// Formats [cents] with [PlanConfig.currencySymbol]: 3500 → `$35`,
/// 1999 → `$19.99`.
String formatPrice(int cents) {
  final whole = cents ~/ 100;
  final rest = cents % 100;
  if (rest == 0) return '${PlanConfig.currencySymbol}$whole';
  return '${PlanConfig.currencySymbol}$whole.${rest.toString().padLeft(2, '0')}';
}
