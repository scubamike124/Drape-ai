import 'dart:io';
import 'dart:typed_data';

/// Mobile/desktop: read a picked image's bytes from its file path.
Future<Uint8List> readLocalBytes(String path) => File(path).readAsBytes();
