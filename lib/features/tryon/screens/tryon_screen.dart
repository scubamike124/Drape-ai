import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../core/widgets/vera_bubble.dart';
import '../../../data/models/item.dart';
// Reads bytes for an uploaded garment (file path on mobile, blob URL on web).
import '../../../core/widgets/local_bytes_web.dart'
    if (dart.library.io) '../../../core/widgets/local_bytes_io.dart';
import '../../closet/providers/closet_providers.dart';
import '../data/gemini_tryon_service.dart';

/// Loads the raw bytes for a garment image, whether it's a bundled asset, a
/// remote URL, or an uploaded local file.
Future<Uint8List> _garmentBytes(String url) async {
  if (url.startsWith('assets/')) {
    return (await rootBundle.load(url)).buffer.asUint8List();
  }
  if (url.startsWith('http')) {
    return (await http.get(Uri.parse(url))).bodyBytes;
  }
  return readLocalBytes(url);
}

class TryOnScreen extends ConsumerStatefulWidget {
  const TryOnScreen({super.key});

  @override
  ConsumerState<TryOnScreen> createState() => _TryOnScreenState();
}

class _TryOnScreenState extends ConsumerState<TryOnScreen> {
  Uint8List? _selfieBytes;
  double? _selfieAspect; // width / height of the uploaded selfie
  String? _garmentId;
  Uint8List? _resultBytes;
  bool _generating = false;
  String? _error;

  bool get _ready => _selfieBytes != null && _garmentId != null && !_generating;

  Future<void> _pickSelfie(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 90);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      // Read the real dimensions so we can show the whole image, uncropped.
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final aspect = frame.image.width / frame.image.height;
      frame.image.dispose();
      if (!mounted) return;
      setState(() {
        _selfieBytes = bytes;
        _selfieAspect = aspect;
      });
    } catch (_) {
      if (mounted) context.showSnack('Couldn’t open the camera / gallery.');
    }
  }

  void _chooseSelfieSource() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DrapeColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: Spacing.sm),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: DrapeColors.ink),
              title: Text('Take a photo', style: sheetContext.text.titleMedium),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickSelfie(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: DrapeColors.ink),
              title: Text('Choose from gallery', style: sheetContext.text.titleMedium),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickSelfie(ImageSource.gallery);
              },
            ),
            const SizedBox(height: Spacing.sm),
          ],
        ),
      ),
    );
  }

  Future<void> _generate() async {
    if (_selfieBytes == null || _garmentId == null || _generating) return;
    final items = ref.read(closetItemsProvider).value ?? const <ClothingItem>[];
    final item = items.where((i) => i.id == _garmentId).firstOrNull;
    if (item == null) return;

    setState(() {
      _generating = true;
      _error = null;
      _resultBytes = null;
    });
    try {
      final garment = await _garmentBytes(item.imageUrl);
      final result = await GeminiTryOnService.generate(selfie: _selfieBytes!, garment: garment);
      if (!mounted) return;
      setState(() => _resultBytes = result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(closetItemsProvider).value ?? const <ClothingItem>[];

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.lg, Spacing.gutter, Spacing.xxl),
        children: [
          Text('Try-On', style: context.text.displaySmall),
          const SizedBox(height: Spacing.lg),
          const VeraMessage(
            message: 'Add a selfie and pick a piece — I’ll show you styled in it before you commit.',
          ),
          const SizedBox(height: Spacing.xl),

          // ── 1 · Selfie ──────────────────────────────────────────────
          Text('1 · Your selfie', style: context.text.titleLarge),
          const SizedBox(height: Spacing.md),
          _SelfieSlot(
            bytes: _selfieBytes,
            aspect: _selfieAspect,
            onTap: _chooseSelfieSource,
          ),

          const SizedBox(height: Spacing.xl),

          // ── 2 · Garment ─────────────────────────────────────────────
          Text('2 · Pick a garment', style: context.text.titleLarge),
          const SizedBox(height: Spacing.md),
          if (items.isEmpty)
            Text('Add pieces to your closet first.', style: context.text.bodyMedium)
          else
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: Spacing.md),
                itemBuilder: (context, i) {
                  final item = items[i];
                  final selected = _garmentId == item.id;
                  return GestureDetector(
                    onTap: () => setState(() => _garmentId = item.id),
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Radii.md),
                          border: Border.all(
                            color: selected ? DrapeColors.clay : DrapeColors.line,
                            width: selected ? 2.5 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: NetworkPhoto(url: item.imageUrl),
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: Spacing.xl),
          FilledButton(
            onPressed: _ready ? _generate : null,
            child: _generating
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: DrapeColors.white),
                  )
                : Text(_resultBytes == null ? 'Generate try-on' : 'Regenerate'),
          ),

          // ── Result ──────────────────────────────────────────────────
          if (_generating) ...[
            const SizedBox(height: Spacing.xl),
            const _Generating(),
          ] else if (_error != null) ...[
            const SizedBox(height: Spacing.lg),
            Text('Couldn’t generate: $_error', style: context.text.bodyMedium!.copyWith(color: DrapeColors.error)),
          ] else if (_resultBytes != null) ...[
            const SizedBox(height: Spacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Result', style: context.text.titleLarge),
                TextButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Re-roll'),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.lg),
              child: Image.memory(_resultBytes!, fit: BoxFit.contain),
            ),
            const SizedBox(height: Spacing.sm),
            Text('Generated by Gemini from your selfie + the garment.', style: context.text.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Long-running generation state — Gemini image generation can take up to a
/// minute, so we set expectations clearly.
class _Generating extends StatelessWidget {
  const _Generating();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: DrapeColors.clayWash,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: DrapeColors.clay),
          const SizedBox(height: Spacing.md),
          Text('Generating your try-on…', style: context.text.titleSmall),
          const SizedBox(height: 2),
          Text('This can take up to a minute.', style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _SelfieSlot extends StatelessWidget {
  const _SelfieSlot({required this.bytes, required this.aspect, required this.onTap});

  final Uint8List? bytes;
  final double? aspect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (bytes == null) {
      // Empty prompt.
      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: 200,
          decoration: BoxDecoration(
            color: DrapeColors.linen,
            borderRadius: BorderRadius.circular(Radii.lg),
            border: Border.all(color: DrapeColors.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_a_photo_outlined, size: 32, color: DrapeColors.ink),
              const SizedBox(height: Spacing.sm),
              Text('Take or upload a selfie', style: context.text.titleSmall),
              const SizedBox(height: 2),
              Text('Camera or gallery', style: context.text.bodySmall),
            ],
          ),
        ),
      );
    }

    // Show the FULL uploaded image at its real aspect ratio — never cropped.
    // The box matches the image's shape (capped in height so very tall photos
    // stay reasonable), and BoxFit.contain guarantees the whole image shows.
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 460),
          child: AspectRatio(
            aspectRatio: aspect ?? (3 / 4),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: DrapeColors.linen,
                borderRadius: BorderRadius.circular(Radii.lg),
                border: Border.all(color: DrapeColors.clay),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(bytes!, fit: BoxFit.contain),
                  Positioned(
                    right: Spacing.sm,
                    bottom: Spacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: DrapeColors.espresso.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.refresh, size: 15, color: DrapeColors.onEspresso),
                          const SizedBox(width: 6),
                          Text(
                            'Replace',
                            style: context.text.labelMedium!.copyWith(color: DrapeColors.onEspresso),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
