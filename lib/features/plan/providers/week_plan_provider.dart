import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A single day's plan: an optional occasion + the chosen closet item ids.
class DayPlan {
  const DayPlan({this.occasion = '', this.itemIds = const []});

  final String occasion;
  final List<String> itemIds;

  bool get isEmpty => occasion.trim().isEmpty && itemIds.isEmpty;
}

/// In-memory week planner keyed by date (yyyy-mm-dd).
class WeekPlanController extends Notifier<Map<String, DayPlan>> {
  @override
  Map<String, DayPlan> build() => {};

  static String keyFor(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DayPlan planFor(DateTime d) => state[keyFor(d)] ?? const DayPlan();

  void save(DateTime d, DayPlan plan) {
    final next = {...state};
    if (plan.isEmpty) {
      next.remove(keyFor(d));
    } else {
      next[keyFor(d)] = plan;
    }
    state = next;
  }

  void clear(DateTime d) {
    final next = {...state}..remove(keyFor(d));
    state = next;
  }
}

final weekPlanProvider =
    NotifierProvider<WeekPlanController, Map<String, DayPlan>>(WeekPlanController.new);
