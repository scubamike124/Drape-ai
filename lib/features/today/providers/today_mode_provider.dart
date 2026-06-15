import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether "Decision Fatigue Mode" is on — Vera auto-picks one outfit a day.
class DecisionFatigueController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final decisionFatigueProvider =
    NotifierProvider<DecisionFatigueController, bool>(DecisionFatigueController.new);
