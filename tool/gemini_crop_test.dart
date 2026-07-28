// Throwaway test — can Gemini return usable bounding boxes so we can crop each
// garment from a closet photo into its own thumbnail?
//
// Run:  dart run tool/gemini_crop_test.dart <closetPhotoPath>
// Writes: tool/out_crop_<n>_<name>.jpg for the first ~10 detected groups.

import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

const _model = 'gemini-2.5-flash';

const _prompt =
    'Inventory this closet photo. GROUP identical garments by simple type + base '
    'colour (e.g. "white shirt", "blue jeans"). For each group return a count and '
    'box_2d = [ymin,xmin,ymax,xmax] (integers 0-1000, normalised) tightly around '
    'ONE representative garment of that group. Use simple base colours and simple '
    'types (shirt, t-shirt, sweater, jeans, pants, dress, jacket, coat, shoes, bag).';

final _schema = {
  'type': 'object',
  'properties': {
    'items': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'type': {'type': 'string'},
          'color': {'type': 'string'},
          'count': {'type': 'integer'},
          'box': {
            'type': 'array',
            'items': {'type': 'integer'},
          },
        },
        'required': ['type', 'color', 'count', 'box'],
      },
    },
  },
  'required': ['items'],
};

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/gemini_crop_test.dart <closetPhotoPath>');
    exit(64);
  }
  final photo = File(args[0]);
  final bytes = photo.readAsBytesSync();
  final key = File('secrets/gemini.key').readAsStringSync().trim();

  final uri = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$key',
  );
  final payload = jsonEncode({
    'contents': [
      {
        'parts': [
          {'text': _prompt},
          {'inlineData': {'mimeType': 'image/jpeg', 'data': base64Encode(bytes)}},
        ],
      },
    ],
    'generationConfig': {'responseMimeType': 'application/json', 'responseSchema': _schema},
  });

  stdout.writeln('→ Detecting + boxing with $_model …');
  final client = HttpClient();
  final req = await client.postUrl(uri);
  req.headers.contentType = ContentType.json;
  req.add(utf8.encode(payload));
  final resp = await req.close();
  final body = await resp.transform(utf8.decoder).join();
  client.close(force: true);
  if (resp.statusCode != 200) {
    stderr.writeln('✗ HTTP ${resp.statusCode}\n$body');
    exit(1);
  }

  final text = (((jsonDecode(body)['candidates'] as List).first as Map)['content']
      as Map)['parts'][0]['text'] as String;
  final items = ((jsonDecode(text) as Map)['items'] as List).cast<Map<String, dynamic>>();
  stdout.writeln('✓ ${items.length} groups. Cropping first 10…\n');

  final src = img.decodeImage(bytes)!;
  final w = src.width, h = src.height;
  var n = 0;
  for (final it in items) {
    if (n >= 10) break;
    final box = (it['box'] as List).cast<num>(); // [ymin,xmin,ymax,xmax] 0-1000
    final y1 = (box[0] / 1000 * h).round().clamp(0, h - 1);
    final x1 = (box[1] / 1000 * w).round().clamp(0, w - 1);
    final y2 = (box[2] / 1000 * h).round().clamp(0, h);
    final x2 = (box[3] / 1000 * w).round().clamp(0, w);
    final cw = (x2 - x1).clamp(1, w - x1);
    final ch = (y2 - y1).clamp(1, h - y1);
    final crop = img.copyCrop(src, x: x1, y: y1, width: cw, height: ch);
    final safe = '${it['color']}_${it['type']}'.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '-');
    final out = 'tool/out_crop_${n}_$safe.jpg';
    File(out).writeAsBytesSync(img.encodeJpg(crop, quality: 85));
    stdout.writeln('  $out  (${it['count']}×)  box=$box');
    n++;
  }
}
