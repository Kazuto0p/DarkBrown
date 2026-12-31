import 'dart:io';

import 'package:material_ui/material_ui.dart';

Widget fileImage(String path, {BoxFit? fit, double? width, double? height}) {
  return Image.file(
    File(path),
    fit: fit,
    width: width,
    height: height,
    errorBuilder: (_, __, ___) => ColoredBox(
      color: const Color(0xFFF7EDE6),
      child: SizedBox(width: width, height: height),
    ),
  );
}
