import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Web: a picked image is a blob:/data: URL — fetch its bytes over HTTP.
Future<Uint8List> readLocalBytes(String url) async {
  final resp = await http.get(Uri.parse(url));
  return resp.bodyBytes;
}
