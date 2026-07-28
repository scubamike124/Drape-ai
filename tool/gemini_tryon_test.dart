// Throwaway local test — NOT shipped in the app.
// Verifies Gemini can place a garment onto a person (the real try-on case).
//
// Run:  dart run tool/gemini_tryon_test.dart <selfiePath> <garmentPath>
// e.g.  dart run tool/gemini_tryon_test.dart secrets/selfie.jpg assets/images/c2.jpg
// Needs: secrets/gemini.key (gitignored), a selfie image, a garment image.
// Writes: tool/out_tryon.png

import 'dart:convert';
import 'dart:io';

const _model = 'gemini-2.5-flash-image';

const _prompt =
    'Create a photorealistic full-body fashion photo of the PERSON in the first '
    'image wearing the GARMENT shown in the second image. Keep the person\'s face, '
    'hair, body shape and pose unchanged. Replace their current clothing with the '
    'garment, fitting it naturally with realistic folds, lighting and shadows. '
    'Neutral studio background. Do not alter the person\'s identity.';

Future<void> main(List<String> args) async {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/gemini_tryon_test.dart <selfiePath> <garmentPath>');
    exit(64);
  }
  final selfie = File(args[0]);
  final garment = File(args[1]);
  for (final f in [selfie, garment]) {
    if (!f.existsSync()) {
      stderr.writeln('✗ File not found: ${f.path}');
      exit(1);
    }
  }

  final keyFile = File('secrets/gemini.key');
  if (!keyFile.existsSync()) {
    stderr.writeln('✗ Missing secrets/gemini.key.');
    exit(1);
  }
  final key = keyFile.readAsStringSync().trim();

  final uri = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$key',
  );
  final payload = jsonEncode({
    'contents': [
      {
        'parts': [
          {'text': _prompt},
          {
            'inlineData': {'mimeType': _mime(selfie.path), 'data': base64Encode(selfie.readAsBytesSync())},
          },
          {
            'inlineData': {'mimeType': _mime(garment.path), 'data': base64Encode(garment.readAsBytesSync())},
          },
        ],
      },
    ],
    'generationConfig': {
      'responseModalities': ['TEXT', 'IMAGE'],
    },
  });

  stdout.writeln('→ Try-on with $_model …\n   person: ${selfie.path}\n   garment: ${garment.path}');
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

  final out = File('tool/out_tryon.png')..writeAsBytesSync(image);
  stdout.writeln('✓ OK in ${sw.elapsedMilliseconds} ms — wrote ${out.path} (${image.length} bytes)');
}

String _mime(String path) {
  final p = path.toLowerCase();
  if (p.endsWith('.png')) return 'image/png';
  if (p.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}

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
