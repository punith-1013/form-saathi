import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:web/web.dart' as web;

const int _maxOcrDimension = 2200;

/// Normalizes any browser-readable image bytes into a standard 8-bit PNG data URL
/// so Tesseract.js / Leptonica can always decode it reliably on Web.
Future<String> buildOcrImageInput(
  Uint8List bytes, {
  required String extension,
}) async {
  if (bytes.isEmpty) {
    throw const FormatException('The selected image file is empty.');
  }

  final contiguousBytes =
      bytes.offsetInBytes == 0 && bytes.lengthInBytes == bytes.buffer.lengthInBytes
          ? bytes
          : Uint8List.fromList(bytes);

  final mimeType = _detectMimeType(contiguousBytes, extension);
  final blob = web.Blob(
    <web.BlobPart>[contiguousBytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );

  // Try fast path with createImageBitmap, then fall back to HTMLImageElement.
  try {
    final bitmap = await web.window.createImageBitmap(blob).toDart;
    try {
      return _renderToPngDataUrl(
        width: bitmap.width,
        height: bitmap.height,
        draw: (ctx, targetW, targetH) {
          ctx.drawImage(bitmap, 0, 0, targetW.toDouble(), targetH.toDouble());
        },
      );
    } finally {
      bitmap.close();
    }
  } catch (_) {
    return _decodeViaImageElement(blob);
  }
}

Future<void> cleanupOcrImageInput(String path) async {
  if (path.startsWith('blob:')) {
    web.URL.revokeObjectURL(path);
  }
}

String _renderToPngDataUrl({
  required int width,
  required int height,
  required void Function(web.CanvasRenderingContext2D ctx, int w, int h) draw,
}) {
  if (width <= 0 || height <= 0) {
    throw const FormatException('The image has invalid dimensions.');
  }

  final maxSide = math.max(width, height);
  final scale = maxSide > _maxOcrDimension ? _maxOcrDimension / maxSide : 1.0;
  final targetW = math.max(1, (width * scale).round());
  final targetH = math.max(1, (height * scale).round());

  final canvas = web.HTMLCanvasElement()
    ..width = targetW
    ..height = targetH;
  final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
  if (ctx == null) {
    throw StateError('Could not initialize browser 2D canvas for OCR.');
  }

  // Fill white background so transparent PNGs remain readable for OCR.
  ctx.fillStyle = '#FFFFFF'.toJS;
  ctx.fillRect(0, 0, targetW.toDouble(), targetH.toDouble());
  draw(ctx, targetW, targetH);

  return canvas.toDataURL('image/png');
}

Future<String> _decodeViaImageElement(web.Blob blob) async {
  final blobUrl = web.URL.createObjectURL(blob);
  try {
    final img = web.HTMLImageElement();
    final completer = Completer<void>();

    img.onLoad.listen((_) {
      if (!completer.isCompleted) completer.complete();
    });
    img.onError.listen((_) {
      if (!completer.isCompleted) {
        completer.completeError(
          const FormatException(
            'Browser could not decode this image. Please try a clear JPG or PNG.',
          ),
        );
      }
    });

    img.src = blobUrl;
    await completer.future;

    return _renderToPngDataUrl(
      width: img.naturalWidth,
      height: img.naturalHeight,
      draw: (ctx, targetW, targetH) {
        ctx.drawImage(img, 0, 0, targetW.toDouble(), targetH.toDouble());
      },
    );
  } finally {
    web.URL.revokeObjectURL(blobUrl);
  }
}

String _detectMimeType(Uint8List bytes, String extension) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  if (bytes.length >= 4 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38) {
    return 'image/gif';
  }
  if (bytes.length >= 2 && bytes[0] == 0x42 && bytes[1] == 0x4D) {
    return 'image/bmp';
  }

  final format = switch (extension.toLowerCase()) {
    'jpg' || 'jpeg' => 'jpeg',
    'webp' => 'webp',
    'gif' => 'gif',
    'bmp' => 'bmp',
    _ => 'png',
  };
  return 'image/$format';
}
