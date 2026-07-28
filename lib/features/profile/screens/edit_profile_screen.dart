import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/user_profile.dart';
import '../providers/profile_providers.dart';

/// Edit the user's profile: change the display name and the profile picture.
/// The picture uploads to Supabase Storage; the name saves to `profiles`.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: AsyncValueView(
        value: profileAsync,
        data: (profile) => _EditProfileForm(profile: profile),
      ),
    );
  }
}

class _EditProfileForm extends ConsumerStatefulWidget {
  const _EditProfileForm({required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<_EditProfileForm> {
  late final TextEditingController _name =
      TextEditingController(text: widget.profile.displayName);
  bool _uploading = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() => _uploading = true);
      await ref.read(profileControllerProvider.notifier).updateAvatar(bytes);
      if (mounted) context.showSnack('Profile picture updated.');
    } catch (e) {
      if (mounted) context.showSnack('Couldn’t update your picture: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _chooseSource() {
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
                _pickAvatar(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: DrapeColors.ink),
              title: Text('Choose from gallery', style: sheetContext.text.titleMedium),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAvatar(ImageSource.gallery);
              },
            ),
            const SizedBox(height: Spacing.sm),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      context.showSnack('Please enter your name.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(profileControllerProvider.notifier).updateName(name);
      if (!mounted) return;
      context.showSnack('Profile saved.');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) context.showSnack('Couldn’t save: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The avatar reflects the latest controller state (so a fresh upload shows
    // immediately), falling back to what this form was opened with.
    final avatarUrl =
        ref.watch(profileControllerProvider).value?.avatarUrl ?? widget.profile.avatarUrl;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.xl, Spacing.gutter, Spacing.xxl),
      children: [
        Center(
          child: GestureDetector(
            onTap: _uploading ? null : _chooseSource,
            child: Stack(
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 112,
                    height: 112,
                    child: avatarUrl != null
                        ? NetworkPhoto(url: avatarUrl)
                        : const ColoredBox(color: DrapeColors.linen),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: DrapeColors.espresso,
                      shape: BoxShape.circle,
                    ),
                    child: _uploading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: DrapeColors.onEspresso),
                          )
                        : const Icon(Icons.photo_camera, size: 16, color: DrapeColors.onEspresso),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Center(
          child: TextButton(
            onPressed: _uploading ? null : _chooseSource,
            child: const Text('Change photo'),
          ),
        ),
        const SizedBox(height: Spacing.xl),
        Text('NAME', style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
        const SizedBox(height: Spacing.sm),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
        const SizedBox(height: Spacing.xl),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: DrapeColors.espresso),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: DrapeColors.onEspresso),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
