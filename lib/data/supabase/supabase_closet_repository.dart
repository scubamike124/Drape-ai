import 'package:supabase_flutter/supabase_flutter.dart';

// Reads a picked/cropped image's bytes from its local reference: a file path on
// mobile/desktop, or a blob:/data: URL on web.
import '../../core/widgets/local_bytes_web.dart'
    if (dart.library.io) '../../core/widgets/local_bytes_io.dart';
import '../models/enums.dart';
import '../models/item.dart';
import '../repositories/repositories.dart';

/// Real closet data backed by Supabase: the `closet_items` table (one row per
/// garment) plus the public `closet` storage bucket for the garment photos.
///
/// On add, the item's [ClothingItem.imageUrl] is a *local* reference (a crop
/// file on mobile, a blob: URL on web). We upload those bytes to the user's own
/// `<uid>/...` folder and persist the resulting public URL. URLs that are
/// already remote (http) or bundled assets are stored as-is.
class SupabaseClosetRepository implements ClosetRepository {
  SupabaseClient get _client => Supabase.instance.client;
  static const _bucket = 'closet';
  static const _table = 'closet_items';

  String get _uid {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not signed in.');
    return user.id;
  }

  @override
  Future<List<ClothingItem>> getItems() async {
    final rows = await _client
        .from(_table)
        .select()
        .eq('user_id', _uid)
        .order('created_at', ascending: false);
    return (rows as List).map((r) => _fromRow(r as Map<String, dynamic>)).toList();
  }

  @override
  Future<ClothingItem?> getItem(String id) async {
    final row = await _client
        .from(_table)
        .select()
        .eq('user_id', _uid)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<void> addItem(ClothingItem item) async {
    final imageUrl = await _resolveImage(item.id, item.imageUrl);
    await _client.from(_table).insert(_toRow(item.copyWith(imageUrl: imageUrl)));
  }

  @override
  Future<void> updateItem(ClothingItem item) async {
    final imageUrl = await _resolveImage(item.id, item.imageUrl);
    await _client
        .from(_table)
        .update(_toRow(item.copyWith(imageUrl: imageUrl)))
        .eq('user_id', _uid)
        .eq('id', item.id);
  }

  @override
  Future<void> deleteItem(String id) async {
    await _client.from(_table).delete().eq('user_id', _uid).eq('id', id);
    // Best-effort removal of the stored image; ignore if it was never uploaded.
    try {
      await _client.storage.from(_bucket).remove(['$_uid/$id.jpg']);
    } catch (_) {}
  }

  // ── image upload ────────────────────────────────────────────────────────
  /// Uploads a local image to storage and returns its public URL. Pass-through
  /// for URLs that are already remote (http) or bundled assets.
  Future<String> _resolveImage(String id, String imageUrl) async {
    if (imageUrl.startsWith('http') || imageUrl.startsWith('assets/')) {
      return imageUrl;
    }
    final bytes = await readLocalBytes(imageUrl);
    final path = '$_uid/$id.jpg';
    await _client.storage.from(_bucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
        );
    final url = _client.storage.from(_bucket).getPublicUrl(path);
    return '$url?v=${bytes.length}'; // length busts any cached previous image
  }

  // ── row mapping ───────────────────────────────────────────────────────────
  Map<String, dynamic> _toRow(ClothingItem i) => {
        'id': i.id,
        'user_id': _uid,
        'image_url': i.imageUrl,
        'name': i.name,
        'category': i.category.name,
        'subcategory': i.subcategory,
        'color': i.color,
        'dominant_color_hex': i.dominantColorHex,
        'secondary_color_hex': i.secondaryColorHex,
        'pattern': i.pattern.name,
        'formality': i.formality.name,
        'material': i.material,
        'brand': i.brand,
        'style_tags': i.styleTags,
        'occasion_tags': i.occasionTags,
        'seasons': i.seasons.map((s) => s.name).toList(),
        'cost': i.cost,
        'notes': i.notes,
        'worn_count': i.wornCount,
        'quantity': i.quantity,
      };

  ClothingItem _fromRow(Map<String, dynamic> r) => ClothingItem(
        id: r['id'] as String,
        imageUrl: r['image_url'] as String,
        name: r['name'] as String? ?? 'Garment',
        category: _enum(Category.values, r['category'], Category.tops),
        subcategory: r['subcategory'] as String?,
        color: r['color'] as String? ?? '',
        dominantColorHex: r['dominant_color_hex'] as String? ?? '#9E9E9E',
        secondaryColorHex: _strList(r['secondary_color_hex']),
        pattern: _enum(Pattern.values, r['pattern'], Pattern.solid),
        formality: _enum(Formality.values, r['formality'], Formality.casual),
        material: r['material'] as String?,
        brand: r['brand'] as String?,
        styleTags: _strList(r['style_tags']),
        occasionTags: _strList(r['occasion_tags']),
        seasons: _strList(r['seasons'])
            .map((s) => _enum(Season.values, s, Season.spring))
            .toList(),
        cost: (r['cost'] as num?)?.toDouble(),
        notes: r['notes'] as String?,
        wornCount: (r['worn_count'] as num?)?.toInt() ?? 0,
        quantity: (r['quantity'] as num?)?.toInt() ?? 1,
      );

  static List<String> _strList(dynamic v) =>
      (v as List?)?.map((e) => e.toString()).toList() ?? const [];

  static T _enum<T extends Enum>(List<T> values, dynamic name, T fallback) {
    final s = name?.toString();
    for (final v in values) {
      if (v.name == s) return v;
    }
    return fallback;
  }
}
