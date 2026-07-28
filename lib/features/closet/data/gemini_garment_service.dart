import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/models/enums.dart';

/// Structured result of analysing a garment photo.
class GarmentAnalysis {
  const GarmentAnalysis({
    required this.name,
    required this.category,
    this.subcategory,
    required this.colorName,
    required this.colorHex,
    required this.pattern,
    this.material,
    this.brand,
    required this.formality,
    required this.seasons,
    required this.styleTags,
  });

  final String name;
  final Category category;
  final String? subcategory;
  final String colorName;
  final String colorHex;
  final Pattern pattern;
  final String? material;
  final String? brand;
  final Formality formality;
  final List<Season> seasons;
  final List<String> styleTags;
}

/// Detects a single garment's attributes from a photo via the secure
/// `analyze-garment` Supabase Edge Function — the Gemini key lives only on the
/// server and the function requires an authenticated user.
class GeminiGarmentService {
  static Future<GarmentAnalysis> analyze(Uint8List bytes) async {
    final Map<String, dynamic> d;
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'analyze-garment',
        body: {'image': base64Encode(bytes)},
      );
      d = (res.data as Map?)?.cast<String, dynamic>() ?? const {};
    } on FunctionException catch (e) {
      final det = e.details;
      final msg = (det is Map && det['message'] is String)
          ? det['message'] as String
          : 'Analysis failed (${e.status}).';
      throw Exception(msg);
    }

    return GarmentAnalysis(
      name: _str(d['name']) ?? 'New piece',
      category: _match(d['category'], Category.values, (c) => c.label, Category.tops),
      subcategory: _str(d['subcategory']),
      colorName: _str(d['colorName']) ?? '',
      colorHex: _hex(d['colorHex']),
      pattern: _match(d['pattern'], Pattern.values, (p) => p.label, Pattern.solid),
      material: _str(d['material']),
      brand: _str(d['brand']),
      formality: _match(d['formality'], Formality.values, (f) => f.label, Formality.casual),
      seasons: _seasons(d['seasons']),
      styleTags: (d['styleTags'] as List?)?.whereType<String>().toList() ?? const [],
    );
  }

  // ── mapping helpers ─────────────────────────────────────────────────────
  static String? _str(dynamic v) {
    final s = v?.toString().trim() ?? '';
    return s.isEmpty ? null : s;
  }

  static T _match<T>(dynamic v, List<T> values, String Function(T) label, T fallback) {
    final s = (v?.toString() ?? '').toLowerCase();
    for (final e in values) {
      if (label(e).toLowerCase() == s) return e;
    }
    return fallback;
  }

  static List<Season> _seasons(dynamic v) {
    if (v is! List) return const [];
    final out = <Season>[];
    for (final s in v) {
      final str = (s?.toString() ?? '').toLowerCase();
      for (final e in Season.values) {
        if (e.label.toLowerCase() == str) {
          out.add(e);
          break;
        }
      }
    }
    return out;
  }

  static String _hex(dynamic v) {
    final s = (v?.toString() ?? '').trim();
    if (RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(s)) {
      return (s.startsWith('#') ? s : '#$s').toUpperCase();
    }
    return '#9E9E9E';
  }
}
