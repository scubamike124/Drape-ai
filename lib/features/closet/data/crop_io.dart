import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Crops [box] (a `[ymin,xmin,ymax,xmax]` rectangle in 0–1000 normalized
/// coordinates) out of [src] and writes it to a temp JPEG, returning the path.
/// Returns null on any failure so callers can fall back to the whole image.
Future<String?> cropGarment(Uint8List src, List<int> box, String id) async {
  if (box.length != 4) return null;
  try {
    final decoded = img.decodeImage(src);
    if (decoded == null) return null;
    final w = decoded.width, h = decoded.height;
    final y1 = (box[0] / 1000 * h).round().clamp(0, h - 1);
    final x1 = (box[1] / 1000 * w).round().clamp(0, w - 1);
    final y2 = (box[2] / 1000 * h).round().clamp(0, h);
    final x2 = (box[3] / 1000 * w).round().clamp(0, w);
    final cw = (x2 - x1).clamp(1, w - x1);
    final ch = (y2 - y1).clamp(1, h - y1);
    final crop = img.copyCrop(decoded, x: x1, y: y1, width: cw, height: ch);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/scan_$id.jpg');
    await file.writeAsBytes(img.encodeJpg(crop, quality: 85));
    return file.path;
  } catch (_) {
    return null;
  }
}
