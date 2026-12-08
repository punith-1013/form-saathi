import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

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
  final blob = web.Blob(
    <web.BlobPart>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'image/$format'),
  );
  return web.URL.createObjectURL(blob);
}

Future<void> cleanupOcrImageInput(String path) async {
  if (path.startsWith('blob:')) web.URL.revokeObjectURL(path);
}
