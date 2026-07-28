import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Generates a photorealistic try-on image via the secure `tryon` Supabase
/// Edge Function — the Gemini key lives only on the server, and the function
/// enforces auth + the free/Pro monthly try-on cap.
class GeminiTryOnService {
  /// Sends the selfie + garment images to the server and returns the generated
  /// result image bytes. Throws with a readable message on failure.
  static Future<Uint8List> generate({
    required Uint8List selfie,
    required Uint8List garment,
  }) async {
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'tryon',
        body: {
          'selfie': base64Encode(selfie),
          'garment': base64Encode(garment),
        },
      );
      final data = res.data;
      final image = (data is Map ? data['image'] : null) as String?;
      if (image == null || image.isEmpty) {
        throw Exception('The server returned no image.');
      }
      return base64Decode(image);
    } on FunctionException catch (e) {
      final det = e.details;
      final msg = (det is Map && det['message'] is String)
          ? det['message'] as String
          : 'Try-on failed (${e.status}).';
      throw Exception(msg);
    }
  }
}
