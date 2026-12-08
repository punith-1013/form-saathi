import 'dart:io';

import 'package:flutter/services.dart';

/// Opens Android's Google Play services document scanner and returns corrected
/// JPEG pages for local OCR. Other platforms use the existing photo picker.
Future<List<Uint8List>?> scanDocumentImages() async {
  if (!Platform.isAndroid) return null;
  const channel = MethodChannel('formsaathi/document_scanner');
  final pages = await channel.invokeListMethod<Uint8List>('scan');
  return pages ?? const <Uint8List>[];
}
