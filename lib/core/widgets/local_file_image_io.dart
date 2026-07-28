import 'dart:io';

import 'package:flutter/material.dart';

/// Mobile/desktop: a picked image is a real file path → load via [Image.file].
Widget localFileImage(String path, BoxFit fit, Widget fallback) {
  return Image.file(File(path), fit: fit, errorBuilder: (_, _, _) => fallback);
}
