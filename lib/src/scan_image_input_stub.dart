import 'dart:typed_data';

Future<String> buildOcrImageInput(
  Uint8List bytes, {
  required String extension,
}) async {
  throw UnsupportedError(
    'Document scanning is not supported on this platform.',
  );
}

Future<void> cleanupOcrImageInput(String path) async {}
