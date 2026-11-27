import 'dart:convert';
import 'dart:typed_data';

Future<String> buildOcrImageInput(
  Uint8List bytes, {
  required String extension,
}) async {
  final format = switch (extension.toLowerCase()) {
    'jpg' || 'jpeg' => 'jpeg',
    'webp' => 'webp',
    'gif' => 'gif',
    'bmp' => 'bmp',
    _ => 'png',
  };
  return 'data:image/$format;base64,${base64Encode(bytes)}';
}

Future<void> cleanupOcrImageInput(String path) async {}
