import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/item.dart';
import '../../closet/providers/closet_providers.dart';
import '../providers/week_plan_provider.dart';
import '../widgets/day_plan_dialog.dart';

final _dow = DateFormat('EEE');

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  late DateTime _weekStart = _mondayOf(DateTime.now());

  DateTime _mondayOf(DateTime d) {
    final date = _dateOnly(d);
    return date.subtract(Duration(days: date.weekday - 1));
  }

  void _shift(int weeks) => setState(() => _weekStart = _weekStart.add(Duration(days: 7 * weeks)));
  void _today() => setState(() => _weekStart = _mondayOf(DateTime.now()));

  @override
  Widget build(BuildContext context) {
    ref.watch(weekPlanProvider); // rebuild on plan changes
    final closet = ref.watch(closetItemsProvider).value ?? const <ClothingItem>[];
    final byId = {for (final it in closet) it.id: it.imageUrl};
    final controller = ref.read(weekPlanProvider.notifier);

    final today = _dateOnly(DateTime.now());
    final days = [for (var i = 0; i < 7; i++) _weekStart.add(Duration(days: i))];
    final wide = MediaQuery.sizeOf(context).width > 860;

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(wide ? 48 : Spacing.gutter, Spacing.xl, wide ? 48 : Spacing.gutter, Spacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PLAN THE WEEK', style: DrapeTypography.eyebrow()),
            const SizedBox(height: Spacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Tomorrow, ', style: DrapeTypography.serif(size: wide ? 40 : 30, weight: FontWeight.w600)),
                    TextSpan(text: 'handled.', style: DrapeTypography.serifItalic(size: wide ? 40 : 30, weight: FontWeight.w600, color: DrapeColors.ink)),
                  ])),
                ),
                if (wide) _WeekNav(onPrev: () => _shift(-1), onToday: _today, onNext: () => _shift(1)),
              ],
            ),
            if (!wide) ...[
              const SizedBox(height: Spacing.md),
              _WeekNav(onPrev: () => _shift(-1), onToday: _today, onNext: () => _shift(1)),
            ],
            const SizedBox(height: Spacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = Spacing.sm;
                if (wide) {
                  final cardW = (constraints.maxWidth - gap * 6) / 7;
                  return Row(
                    children: [
                      for (var i = 0; i < 7; i++) ...[
                        if (i > 0) const SizedBox(width: gap),
                        SizedBox(
                          width: cardW,
                          child: _DayCard(
                            day: days[i],
                            isToday: _dateOnly(days[i]) == today,
                            plan: controller.planFor(days[i]),
                            thumbUrls: _urlsFor(controller.planFor(days[i]).itemIds, byId),
                            onTap: () => showDayPlanDialog(context, days[i]),
                          ),
                        ),
                      ],
                    ],
                  );
                }
                return SizedBox(
                  height: 200,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    separatorBuilder: (_, _) => const SizedBox(width: gap),
                    itemBuilder: (context, i) => SizedBox(
                      width: 140,
                      child: _DayCard(
                        day: days[i],
                        isToday: _dateOnly(days[i]) == today,
                        plan: controller.planFor(days[i]),
                        thumbUrls: _urlsFor(controller.planFor(days[i]).itemIds, byId),
                        onTap: () => showDayPlanDialog(context, days[i]),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: Spacing.lg),
            Text('Tap a day to lay out tomorrow’s fit. Save it once, stop deciding at 7am.',
                style: context.text.bodyMedium),
          ],
        ),
      ),
    );
  }

  List<String> _urlsFor(List<String> ids, Map<String, String> byId) =>
      [for (final id in ids) if (byId[id] != null) byId[id]!];
}

class _WeekNav extends StatelessWidget {
  const _WeekNav({required this.onPrev, required this.onToday, required this.onNext});

  final VoidCallback onPrev;
  final VoidCallback onToday;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _NavBtn(label: '← PREV', onTap: onPrev),
        const SizedBox(width: Spacing.sm),
        _NavBtn(label: 'TODAY', onTap: onToday),
        const SizedBox(width: Spacing.sm),
        _NavBtn(label: 'NEXT →', onTap: onNext),
      ],
    );
  }
}

class _NavBtn extends StatelessWidget {
  const _NavBtn({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrapeColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
        side: const BorderSide(color: DrapeColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(label, style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.isToday,
    required this.plan,
    required this.thumbUrls,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final DayPlan plan;
  final List<String> thumbUrls;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPlan = !plan.isEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 200,
        padding: const EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          color: DrapeColors.linen,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: isToday ? DrapeColors.ink : DrapeColors.line, width: isToday ? 1.6 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_dow.format(day).toUpperCase(), style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
                const Spacer(),
                if (isToday) Text('TODAY', style: DrapeTypography.eyebrow()),
              ],
            ),
            const SizedBox(height: 2),
            Text('${day.day}', style: DrapeTypography.serif(size: 26, weight: FontWeight.w600)),
            Expanded(
              child: hasPlan
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (thumbUrls.isNotEmpty)
                          Row(
                            children: [
                              for (final u in thumbUrls.take(2)) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: SizedBox(width: 40, height: 52, child: NetworkPhoto(url: u)),
                                ),
                                const SizedBox(width: 4),
                              ],
                            ],
                          ),
                        const SizedBox(height: 6),
                        Text(
                          plan.occasion.isNotEmpty ? plan.occasion : '${plan.itemIds.length} pieces',
                          style: DrapeTypography.eyebrow(color: DrapeColors.clay),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    )
                  : Center(child: Text('+ PLAN', style: DrapeTypography.eyebrow(color: DrapeColors.mist))),
            ),
          ],
        ),
      ),
    );
  }
}
