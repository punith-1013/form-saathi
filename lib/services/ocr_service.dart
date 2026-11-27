import 'dart:typed_data';
import 'package:pdfx/pdfx.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

import '../src/scan_image_input_stub.dart'
    if (dart.library.io) '../src/scan_image_input_io.dart'
    if (dart.library.js_interop) '../src/scan_image_input_web.dart'
    as scan_image;

/// OCR Extraction service supporting both English and Kannada documents.
class OcrService {
  /// Extracts text from an image (PNG, JPG, etc.) using Tesseract OCR.
  static Future<String> extractTextFromImage(
    Uint8List bytes, {
    required String extension,
    String language = 'eng+kan',
  }) async {
    final input = await scan_image.buildOcrImageInput(
      bytes,
      extension: extension,
    );
    try {
      return await TesseractOcr.extractText(
        input,
        config: OCRConfig(
          language: language,
          engine: OCREngine.tesseract,
          options: {TesseractConfig.ocrEngineMode: '1'},
        ),
      );
    } catch (_) {
      return '';
    } finally {
      await scan_image.cleanupOcrImageInput(input);
    }
  }

  /// Extracts text from a multi-page PDF document.
  static Future<String> extractTextFromPdf(
    Uint8List bytes, {
    String language = 'eng+kan',
  }) async {
    final document = await PdfDocument.openData(bytes);
    final pageTexts = <String>[];
    try {
      final pageCount = document.pagesCount < 6 ? document.pagesCount : 6;
      for (var pageNumber = 1; pageNumber <= pageCount; pageNumber++) {
        final page = await document.getPage(pageNumber);
        try {
          final rendered = await page.render(
            width: page.width * 2,
            height: page.height * 2,
            format: PdfPageImageFormat.png,
          );
          if (rendered != null) {
            final pageText = await extractTextFromImage(
              rendered.bytes,
              extension: 'png',
              language: language,
            );
            if (pageText.trim().isNotEmpty) {
              pageTexts.add(pageText.trim());
            }
          }
        } finally {
          await page.close();
        }
      }
    } finally {
      await document.close();
    }
    return pageTexts.join('\n\n');
  }

  /// Extracts structured fields from OCR output.
  static Map<String, String> extractStructuredFields(String rawText) {
    final results = <String, String>{};
    if (rawText.trim().isEmpty) return results;

    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // 1. Aadhaar Card Pattern (12 digits, often 4-4-4)
    final aadhaarMatch = RegExp(r'\b\d{4}\s\d{4}\s\d{4}\b|\b\d{12}\b').firstMatch(rawText);
    if (aadhaarMatch != null) {
      final val = aadhaarMatch.group(0)!.replaceAll(' ', '');
      results['Aadhaar number'] = val;
    }

    // 2. PAN Card Pattern (5 uppercase letters, 4 digits, 1 uppercase letter)
    final panMatch = RegExp(r'\b[A-Z]{5}[0-9]{4}[A-Z]{1}\b').firstMatch(rawText.toUpperCase());
    if (panMatch != null) {
      results['PAN card number'] = panMatch.group(0)!;
    }

    // 3. Date of Birth Pattern (DD/MM/YYYY or DD-MM-YYYY)
    final dobMatch = RegExp(
      r'(?:DOB|Date of Birth|Birth Date|ಹುಟ್ಟಿದ ದಿನಾಂಕ)[:\s]*([0-9]{2}[/-][0-9]{2}[/-][0-9]{4})',
      caseSensitive: false,
    ).firstMatch(rawText) ?? RegExp(r'\b([0-9]{2}[/-][0-9]{2}[/-][0-9]{4})\b').firstMatch(rawText);
    if (dobMatch != null) {
      results['Date of birth'] = dobMatch.group(1)!.replaceAll('-', '/');
    }

    // 4. Mobile Number (10 digits starting with 6-9)
    final phoneMatch = RegExp(
      r'(?:Mob|Mobile|Phone|Tel|ಮೊಬೈಲ್)[:\s]*([6-9]\d{9})\b',
      caseSensitive: false,
    ).firstMatch(rawText) ?? RegExp(r'\b([6-9]\d{9})\b').firstMatch(rawText);
    if (phoneMatch != null) {
      results['Mobile number'] = phoneMatch.group(1)!;
    }

    // 5. PIN Code (6 digits starting with 1-9)
    final pinMatch = RegExp(
      r'(?:PIN|Pincode|PIN Code|ಪಿನ್ ಕೋಡ್)[:\s]*([1-9][0-9]{5})\b',
      caseSensitive: false,
    ).firstMatch(rawText) ?? RegExp(r'\b([1-9][0-9]{5})\b').firstMatch(rawText);
    if (pinMatch != null) {
      results['PIN code'] = pinMatch.group(1)!;
    }

    // 6. IFSC Code
    final ifscMatch = RegExp(r'\b[A-Z]{4}0[A-Z0-9]{6}\b').firstMatch(rawText.toUpperCase());
    if (ifscMatch != null) {
      results['IFSC'] = ifscMatch.group(0)!;
    }

    // 7. Name heuristics
    for (final line in lines) {
      if (RegExp(r'^(?:Name|Full Name|ಹೆಸರು)[:\s]+(.+)$', caseSensitive: false).hasMatch(line)) {
        final m = RegExp(r'^(?:Name|Full Name|ಹೆಸರು)[:\s]+(.+)$', caseSensitive: false).firstMatch(line);
        if (m != null) {
          final n = m.group(1)!.trim();
          results['Full name'] = n;
          results['Applicant full name'] = n;
          results['Account holder name'] = n;
          break;
        }
      }
    }

    return results;
  }
}
