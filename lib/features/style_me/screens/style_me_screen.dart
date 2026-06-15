import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/drape_chip.dart';
import '../../../core/widgets/outfit_card.dart';
import '../../../core/widgets/vera_bubble.dart';
import '../../../data/mock/mock_data.dart';
import '../../../data/models/occasion.dart';
import '../../today/providers/outfit_providers.dart';
import '../providers/style_me_controller.dart';

class StyleMeScreen extends ConsumerStatefulWidget {
  const StyleMeScreen({super.key});

  @override
  ConsumerState<StyleMeScreen> createState() => _StyleMeScreenState();
}

class _StyleMeScreenState extends ConsumerState<StyleMeScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _generate() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    ref.read(styleMeControllerProvider.notifier).generate(StyleRequest(occasion: text));
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(styleMeControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Style Me')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.lg, Spacing.gutter, Spacing.xxl),
            children: [
          const VeraMessage(message: 'Where are you headed? I’ll build looks from what you own.'),
          const SizedBox(height: Spacing.lg),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _generate(),
            decoration: const InputDecoration(hintText: 'e.g. Dinner date, Office Monday…'),
          ),
          const SizedBox(height: Spacing.md),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final s in MockData.occasionSuggestions)
                DrapeChoiceChip(
                  label: s,
                  selected: _controller.text == s,
                  onTap: () {
                    setState(() => _controller.text = s);
                    _generate();
                  },
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          FilledButton(onPressed: _generate, child: const Text('Style me')),
          const SizedBox(height: Spacing.xl),
          result.when(
            data: (outfits) {
              if (outfits == null) return const SizedBox.shrink();
              if (outfits.isEmpty) {
                return Text('No looks yet — try another occasion.', style: context.text.bodyMedium);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${outfits.length} looks for you', style: context.text.titleLarge),
                  const SizedBox(height: Spacing.md),
                  for (final o in outfits) ...[
                    OutfitCard(outfit: o, itemImageUrls: outfitImageUrls(o)),
                    const SizedBox(height: Spacing.lg),
                  ],
                ],
              );
            },
            loading: () => const _Generating(),
            error: (_, _) => Text('That didn’t take. Try again?', style: context.text.bodyMedium),
          ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Generating extends StatelessWidget {
  const _Generating();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Spacing.xl),
      decoration: BoxDecoration(
        color: DrapeColors.clayWash,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: DrapeColors.clay),
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Text('Vera is pulling looks together…', style: context.text.bodyMedium),
          ),
        ],
      ),
    );
  }
}
