import 'package:flutter/material.dart';

/// Web: a picked image is a blob:/data: URL → [Image.network] handles it.
Widget localFileImage(String url, BoxFit fit, Widget fallback) {
  return Image.network(url, fit: fit, errorBuilder: (_, _, _) => fallback);
}
