import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/subscription_provider.dart';

/// Persists a subscription to Supabase: records the payment in `subscriptions`
/// (so admin earnings can be summed) and flips the user's profile to Pro.
///
/// Real store billing (Play / App Store / Stripe) would replace the price table
/// and call this from a verified server-side receipt; for now the paywall passes
/// the displayed price straight through.
class SubscriptionRepository {
  SupabaseClient get _client => Supabase.instance.client;

  /// USD price shown on the paywall for each plan.
  static const Map<BillingPlan, double> prices = {
    BillingPlan.monthly: 7.99,
    BillingPlan.annual: 59.99,
  };

  Future<void> recordSubscription(BillingPlan plan) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not signed in.');

    final amount = prices[plan]!;
    final now = DateTime.now().toUtc();
    final expiry = plan == BillingPlan.annual
        ? DateTime.utc(now.year + 1, now.month, now.day)
        : DateTime.utc(now.year, now.month + 1, now.day);

    await _client.from('subscriptions').insert({
      'user_id': user.id,
      'plan': plan.name,
      'amount': amount,
      'currency': 'USD',
      'status': 'active',
      'expires_at': expiry.toIso8601String(),
    });

    await _client.from('profiles').upsert({
      'id': user.id,
      'is_pro': true,
      'plan_expiry': expiry.toIso8601String(),
    });
  }
}
