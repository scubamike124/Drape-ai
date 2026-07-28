// Throwaway local test — NOT shipped in the app.
// Verifies the Gemini image-generation API key + model work (text -> image).
//
// Run:  dart run tool/gemini_smoke_test.dart
// Needs: secrets/gemini.key  (one line, your API key; gitignored)
// Writes: tool/out_smoke.png
//
// If the model id is wrong/unavailable, the raw API error is printed so you
// can adjust `_model` below (confirm the current id in Google AI Studio).

import 'dart:convert';
import 'dart:io';

// Gemini image-generation / editing model. Adjust if AI Studio shows another id.
const _model = 'gemini-2.5-flash-image';

const _prompt =
    'A photorealistic studio product photograph of a folded camel wool blazer '
    'on a clean neutral background, soft natural lighting, high detail.';

Future<void> main() async {
  final keyFile = File('secrets/gemini.key');
  if (!keyFile.existsSync()) {
    stderr.writeln('✗ Missing secrets/gemini.key — create it with your API key on one line.');
    exit(1);
  }
  final key = keyFile.readAsStringSync().trim();
  if (key.isEmpty) {
    stderr.writeln('✗ secrets/gemini.key is empty.');
    exit(1);
  }

  final uri = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$key',
  );
  final payload = jsonEncode({
    'contents': [
      {
        'parts': [
          {'text': _prompt},
        ],
      },
    ],
    'generationConfig': {
      'responseModalities': ['TEXT', 'IMAGE'],
    },
  });

  stdout.writeln('→ Calling $_model …');
  final sw = Stopwatch()..start();

  final client = HttpClient();
  late HttpClientResponse resp;
  late String respBody;
  try {
    final req = await client.postUrl(uri);
    req.headers.contentType = ContentType.json;
    req.add(utf8.encode(payload));
    resp = await req.close();
    respBody = await resp.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
  sw.stop();

  if (resp.statusCode != 200) {
    stderr.writeln('✗ HTTP ${resp.statusCode} (${sw.elapsedMilliseconds} ms)');
    stderr.writeln(respBody);
    exit(1);
  }

  final image = _firstImageBytes(respBody);
  if (image == null) {
    stderr.writeln('✗ No image in response (${sw.elapsedMilliseconds} ms). Raw:');
    stderr.writeln(respBody);
    exit(1);
  }

  final out = File('tool/out_smoke.png')..writeAsBytesSync(image);
  stdout.writeln('✓ OK in ${sw.elapsedMilliseconds} ms — wrote ${out.path} (${image.length} bytes)');
}

/// Pulls the first inline image's bytes out of a generateContent response.
List<int>? _firstImageBytes(String responseBody) {
  final json = jsonDecode(responseBody) as Map<String, dynamic>;
  final candidates = json['candidates'] as List?;
  if (candidates == null || candidates.isEmpty) return null;
  final content = (candidates.first as Map)['content'] as Map?;
  final parts = content?['parts'] as List?;
  if (parts == null) return null;
  for (final p in parts) {
    final part = p as Map;
    final inline = part['inlineData'] ?? part['inline_data'];
    if (inline is Map && inline['data'] is String) {
      return base64Decode(inline['data'] as String);
    }
  }
  return null;
}
