import 'dart:typed_data';

/// Web fallback: no file-system cropping — callers use the whole photo instead.
Future<String?> cropGarment(Uint8List src, List<int> box, String id) async => null;
