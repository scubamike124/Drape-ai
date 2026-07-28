import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/models/enums.dart';

/// One detected group of identical garments from a closet photo.
class ClosetGroup {
  const ClosetGroup({
    required this.name,
    required this.category,
    required this.color,
    required this.colorHex,
    required this.count,
    required this.box,
  });

  final String name; // e.g. "White shirt"
  final Category category;
  final String color;
  final String colorHex;
  final int count;
  final List<int> box; // [ymin,xmin,ymax,xmax] 0–1000, may be empty
}

/// Inventories a whole closet from one photo via the secure `scan-closet`
/// Supabase Edge Function — the Gemini key lives only on the server, and the
/// function enforces auth + the free/Pro usage cap.
class GeminiClosetService {
  static Future<List<ClosetGroup>> scan(Uint8List bytes) async {
    final List items;
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'scan-closet',
        body: {'image': base64Encode(bytes)},
      );
      final data = res.data;
      items = (data is Map ? data['items'] : null) as List? ?? const [];
    } on FunctionException catch (e) {
      final d = e.details;
      final msg = (d is Map && d['message'] is String) ? d['message'] as String : 'Scan failed (${e.status}).';
      throw Exception(msg);
    }

    return items.map((raw) {
      final m = raw as Map;
      return ClosetGroup(
        name: (m['name']?.toString().trim().isNotEmpty ?? false) ? m['name'].toString().trim() : 'Garment',
        category: _category(m['category']),
        color: m['color']?.toString() ?? '',
        colorHex: _hex(m['colorHex']),
        count: (m['count'] is num) ? (m['count'] as num).toInt().clamp(1, 99) : 1,
        box: (m['box'] as List?)?.whereType<num>().map((n) => n.toInt()).toList() ?? const [],
      );
    }).toList();
  }

  static Category _category(dynamic v) {
    final s = (v?.toString() ?? '').toLowerCase();
    for (final c in Category.values) {
      if (c.label.toLowerCase() == s) return c;
    }
    return Category.tops;
  }

  static String _hex(dynamic v) {
    final s = (v?.toString() ?? '').trim();
    if (RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(s)) {
      return (s.startsWith('#') ? s : '#$s').toUpperCase();
    }
    return '#9E9E9E';
  }
}
