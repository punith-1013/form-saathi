import 'dart:typed_data';

/// Returns null on platforms without the native page scanner.
Future<List<Uint8List>?> scanDocumentImages() async => null;
