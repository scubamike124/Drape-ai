import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    // Simulate the platform billing round-trip.
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    state = SubscriptionState(isPro: true, plan: plan);
  }

  /// Demo restore — nothing to restore unless already subscribed this session.
  bool restore() => state.isPro;

  void cancel() => state = const SubscriptionState();
}

final subscriptionProvider =
    NotifierProvider<SubscriptionController, SubscriptionState>(SubscriptionController.new);
