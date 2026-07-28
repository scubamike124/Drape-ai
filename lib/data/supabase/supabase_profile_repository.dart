import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../repositories/repositories.dart';

/// Real profile data backed by Supabase: the `profiles` table (name, avatar,
/// pro status) plus the authenticated user's email. Profile pictures live in
/// the public `avatars` storage bucket under the user's own uid folder.
///
/// Some `UserProfile` fields (handle, bio, referrals…) aren't persisted yet, so
/// they're derived from the account or left at sensible defaults — only `name`
/// and `avatar_url` round-trip to the backend for now.
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseClient get _client => Supabase.instance.client;
  static const _bucket = 'avatars';

  User get _user {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not signed in.');
    return user;
  }

  @override
  Future<UserProfile> getProfile() async {
    final user = _user;
    final row = await _client
        .from('profiles')
        .select('name, avatar_url, is_pro')
        .eq('id', user.id)
        .maybeSingle();

    final metaName = user.userMetadata?['name'] as String?;
    final name = (row?['name'] as String?)?.trim();
    final email = user.email ?? '';
    final displayName = (name != null && name.isNotEmpty)
        ? name
        : (metaName != null && metaName.isNotEmpty)
            ? metaName
            : _emailPrefix(email);

    return UserProfile(
      id: user.id,
      displayName: displayName,
      handle: _handle(displayName, email),
      avatarUrl: row?['avatar_url'] as String?,
      isPro: (row?['is_pro'] as bool?) ?? false,
      referralCode: _referralCode(displayName, user.id),
    );
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await _client.from('profiles').upsert({
      'id': _user.id,
      'name': profile.displayName,
      'avatar_url': profile.avatarUrl,
    });
  }

  @override
  Future<String> uploadAvatar(Uint8List bytes) async {
    final user = _user;
    // Files must sit under "<uid>/..." for the storage RLS policy to allow the
    // write. A fixed name + upsert keeps one avatar per user; the version query
    // param busts any cached copy of the previous picture.
    final path = '${user.id}/avatar.jpg';
    await _client.storage.from(_bucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
        );
    final url = _client.storage.from(_bucket).getPublicUrl(path);
    return '$url?v=${DateTime.now().millisecondsSinceEpoch}';
  }

  // ── derivations ───────────────────────────────────────────────────────────
  static String _emailPrefix(String email) {
    final at = email.indexOf('@');
    final prefix = at > 0 ? email.substring(0, at) : email;
    return prefix.isEmpty ? 'You' : prefix;
  }

  static String _handle(String name, String email) {
    final base = name.isNotEmpty ? name : _emailPrefix(email);
    final slug = base.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '.');
    return slug.replaceAll(RegExp(r'^\.+|\.+$'), '');
  }

  static String _referralCode(String name, String id) {
    final first = name.split(RegExp(r'\s+')).first.toUpperCase();
    final suffix = id.replaceAll('-', '').substring(0, 4).toUpperCase();
    return '$first-$suffix';
  }
}
