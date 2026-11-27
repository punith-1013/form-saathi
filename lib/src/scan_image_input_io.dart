import 'dart:io';
import 'dart:typed_data';

Future<String> buildOcrImageInput(
  Uint8List bytes, {
  required String extension,
}) async {
  final directory = await Directory.systemTemp.createTemp('formsaathi_scan_');
  final safeExtension = extension.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
  final file = File(
    '${directory.path}/page.${safeExtension.isEmpty ? 'png' : safeExtension}',
  );
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<void> cleanupOcrImageInput(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
  final parent = file.parent;
  if (parent.path.contains('formsaathi_scan_') && await parent.exists()) {
    await parent.delete(recursive: true);
  }
}
