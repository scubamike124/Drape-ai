import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/subscription_repository.dart';

enum BillingPlan { annual, monthly }

class SubscriptionState {
  const SubscriptionState({this.isPro = false, this.plan});

  final bool isPro;
  final BillingPlan? plan;
}

/// Mock subscription. Simulates a store purchase with a delay, then flips to Pro.
class SubscriptionController extends Notifier<SubscriptionState> {
  @override
  SubscriptionState build() => const SubscriptionState();

  Future<void> subscribe(BillingPlan plan) async {
    // Simulate the platform billing round-trip, then persist the purchase to
    // Supabase (records the payment for admin earnings + flips the profile to
    // Pro so usage limits lift across devices).
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    await ref.read(subscriptionRepositoryProvider).recordSubscription(plan);
    state = SubscriptionState(isPro: true, plan: plan);
  }

  /// Demo restore — nothing to restore unless already subscribed this session.
  bool restore() => state.isPro;

  void cancel() => state = const SubscriptionState();
}

final subscriptionRepositoryProvider =
    Provider<SubscriptionRepository>((ref) => SubscriptionRepository());

final subscriptionProvider =
    NotifierProvider<SubscriptionController, SubscriptionState>(SubscriptionController.new);
