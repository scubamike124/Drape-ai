// Throwaway test — can Gemini inventory a WHOLE closet from one photo?
// Run:  dart run tool/gemini_closet_test.dart <closetPhotoPath>
// Needs: secrets/gemini.key

import 'dart:convert';
import 'dart:io';

const _model = 'gemini-2.5-flash';

const _prompt =
    'This is a photo of a closet / wardrobe / clothing rack containing MANY '
    'clothing items. Identify EVERY distinct garment you can see. Group '
    'identical garments (same type AND same colour) into one entry with a count. '
    'Return the full inventory.';

final _schema = {
  'type': 'object',
  'properties': {
    'items': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'type': {'type': 'string'}, // e.g. shirt, t-shirt, jeans, suit, dress
          'category': {
            'type': 'string',
            'enum': ['Tops', 'Bottoms', 'Outerwear', 'Dresses', 'Shoes', 'Bags', 'Accessories'],
          },
          'color': {'type': 'string'},
          'colorHex': {'type': 'string'},
          'count': {'type': 'integer'},
        },
        'required': ['type', 'category', 'color', 'count'],
      },
    },
  },
  'required': ['items'],
};

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/gemini_closet_test.dart <closetPhotoPath>');
    exit(64);
  }
  final photo = File(args[0]);
  if (!photo.existsSync()) {
    stderr.writeln('✗ Not found: ${photo.path}');
    exit(1);
  }
  final key = File('secrets/gemini.key').readAsStringSync().trim();

  final uri = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$key',
  );
  final payload = jsonEncode({
    'contents': [
      {
        'parts': [
          {'text': _prompt},
          {
            'inlineData': {'mimeType': 'image/jpeg', 'data': base64Encode(photo.readAsBytesSync())},
          },
        ],
      },
    ],
    'generationConfig': {'responseMimeType': 'application/json', 'responseSchema': _schema},
  });

  stdout.writeln('→ Inventorying ${photo.path} with $_model …');
  final sw = Stopwatch()..start();
  final client = HttpClient();
  late String body;
  late int status;
  try {
    final req = await client.postUrl(uri);
    req.headers.contentType = ContentType.json;
    req.add(utf8.encode(payload));
    final resp = await req.close();
    status = resp.statusCode;
    body = await resp.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
  sw.stop();

  if (status != 200) {
    stderr.writeln('✗ HTTP $status\n$body');
    exit(1);
  }

  final text = (((jsonDecode(body)['candidates'] as List).first as Map)['content']
      as Map)['parts'][0]['text'] as String;
  final data = jsonDecode(text) as Map<String, dynamic>;
  final items = (data['items'] as List).cast<Map<String, dynamic>>();

  stdout.writeln('✓ ${sw.elapsedMilliseconds} ms — ${items.length} distinct entries:\n');
  var total = 0;
  for (final it in items) {
    final n = (it['count'] ?? 1) as int;
    total += n;
    stdout.writeln('  ${n.toString().padLeft(2)} × ${it['color']} ${it['type']}  '
        '[${it['category']}]  ${it['colorHex'] ?? ''}');
  }
  stdout.writeln('\n  Total garments counted: $total');
}
