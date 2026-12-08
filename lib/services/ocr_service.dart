import 'dart:typed_data';

import 'package:pdfx/pdfx.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

import '../models/form_catalogue_model.dart';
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
          options: {
            TesseractConfig.ocrEngineMode: '1',
            TesseractConfig.pageSegMode: PageSegmentationMode.auto,
            TesseractConfig.preserveInterwordSpaces: '1',
          },
        ),
      );
    } catch (error) {
      throw StateError('OCR could not read this image: $error');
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

  /// Extracts structured fields from OCR output, supporting English and Kannada
  /// labels with values on either the same line or the following line(s).
  static Map<String, String> extractStructuredFields(String rawText) {
    final results = <String, String>{};
    if (rawText.trim().isEmpty) return results;

    final rawLines = rawText.split(RegExp(r'[\r\n]+'));
    final lines = rawLines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // 1. Aadhaar number (labeled same-line/next-line or 12-digit / 4-4-4 pattern)
    final aadhaarLabeled = _extractAfterLabel(
      lines,
      RegExp(
        r'^(?:[\d.)\s-]*)?(?:aadhaar|aadhar|uid)(?:\s*(?:no|number|card))?|^(?:[\d.)\s-]*)?(?:ಆಧಾರ್(?:\s*ಸಂಖ್ಯೆ)?)',
        caseSensitive: false,
      ),
    );
    final aadhaarFromLabel = aadhaarLabeled == null
        ? null
        : RegExp(r'\b(\d{4}[\s-]?\d{4}[\s-]?\d{4})\b')
            .firstMatch(aadhaarLabeled);
    final aadhaarMatch = aadhaarFromLabel ??
        RegExp(r'\b(\d{4}[\s-]\d{4}[\s-]\d{4})\b|\b(\d{12})\b')
            .firstMatch(rawText);
    if (aadhaarMatch != null) {
      final raw = (aadhaarMatch.group(1) ?? aadhaarMatch.group(2) ?? '')
          .replaceAll(RegExp(r'[\s-]'), '');
      if (RegExp(r'^\d{12}$').hasMatch(raw)) {
        results['Aadhaar number'] = raw;
      }
    }

    // 2. PAN card number (5 letters, 4 digits, 1 letter)
    final panMatch = RegExp(r'\b([A-Z]{5}[0-9]{4}[A-Z])\b')
        .firstMatch(rawText.toUpperCase());
    if (panMatch != null) {
      results['PAN card number'] = panMatch.group(1)!;
    }

    // 3. Date of Birth (same-line or next-line, normalized to DD/MM/YYYY)
    final dobLabeled = _extractAfterLabel(
      lines,
      RegExp(
        r'^(?:[\d.)\s-]*)?(?:d\.?\s*o\.?\s*b\.?|date\s+of\s+birth|birth\s*date|ಹುಟ್ಟಿದ\s*ದಿನಾಂಕ|ಜನ್ಮ\s*ದಿನಾಂಕ)',
        caseSensitive: false,
      ),
    );
    final dobPattern = RegExp(
      r'\b(\d{1,2})\s*[/.\-]\s*(\d{1,2})\s*[/.\-]\s*(\d{4})\b',
    );
    final dobMatch = (dobLabeled != null ? dobPattern.firstMatch(dobLabeled) : null) ??
        dobPattern.firstMatch(rawText);
    if (dobMatch != null) {
      final dd = dobMatch.group(1)!.padLeft(2, '0');
      final mm = dobMatch.group(2)!.padLeft(2, '0');
      final yyyy = dobMatch.group(3)!;
      results['Date of birth'] = '$dd/$mm/$yyyy';
    }

    // 4. Mobile / Phone number (same-line or next-line, handles +91 / spaces)
    final phoneLabeled = _extractAfterLabel(
      lines,
      RegExp(
        r'^(?:[\d.)\s-]*)?(?:mob(?:ile)?(?:\s*(?:no|number))?|phone(?:\s*(?:no|number))?|contact(?:\s*(?:no|number))?|tel(?:ephone)?|ph(?:\s*no)?|ಮೊಬೈಲ್(?:\s*ಸಂಖ್ಯೆ)?|ದೂರವಾಣಿ(?:\s*ಸಂಖ್ಯೆ)?|ಫೋನ್(?:\s*ಸಂಖ್ಯೆ)?)',
        caseSensitive: false,
      ),
    );
    final phoneFromLabel =
        phoneLabeled == null ? null : _extractIndianMobile(phoneLabeled);
    final phoneMatch = phoneFromLabel ?? _extractIndianMobile(rawText);
    if (phoneMatch != null) {
      results['Mobile number'] = phoneMatch;
    }

    // 5. Address (same-line or multi-line after Address / ವಿಳಾಸ label)
    final address = _extractAddress(lines);
    if (address != null && address.isNotEmpty) {
      results['Current address'] = address;
    }

    // 6. PIN code (prefer labeled PIN / ಪಿನ್ ಕೋಡ್, fallback to 6-digit code in address or text)
    final pinLabeled = _extractAfterLabel(
      lines,
      RegExp(
        r'^(?:[\d.)\s-]*)?(?:pin\s*code|pincode|postal\s*code|pin|ಪಿನ್\s*ಕೋಡ್|ಪಿನ್)',
        caseSensitive: false,
      ),
    );
    final pinPattern = RegExp(r'\b([1-9][0-9]{2}\s?[0-9]{3})\b');
    final pinMatch = (pinLabeled != null ? pinPattern.firstMatch(pinLabeled) : null) ??
        (address != null ? pinPattern.firstMatch(address) : null) ??
        RegExp(
          r'(?:PIN|Pincode|PIN\s*Code|ಪಿನ್\s*ಕೋಡ್)\s*[:\-]?\s*([1-9][0-9]{2}\s?[0-9]{3})\b',
          caseSensitive: false,
        ).firstMatch(rawText) ??
        RegExp(r'(?<!\d)([1-9][0-9]{5})(?!\d)').firstMatch(rawText);
    if (pinMatch != null) {
      final cleanPin = pinMatch.group(1)!.replaceAll(' ', '');
      if (RegExp(r'^[1-9][0-9]{5}$').hasMatch(cleanPin)) {
        results['PIN code'] = cleanPin;
      }
    }

    // 7. IFSC Code
    final ifscMatch = RegExp(r'\b([A-Z]{4}0[A-Z0-9]{6})\b')
        .firstMatch(rawText.toUpperCase());
    if (ifscMatch != null) {
      results['IFSC'] = ifscMatch.group(1)!;
    }

    // 8. Name heuristics (same-line or next-line; excludes nominee/parent/bank labels)
    final excludedNameLabel = RegExp(
      r'\b(?:nominee|father|mother|husband|wife|spouse|guardian|bank|branch|company)\b|ನಾಮಿನಿ|ತಂದೆ|ತಾಯಿ|ಪತಿ|ಪತ್ನಿ|ಬ್ಯಾಂಕ್|ಶಾಖೆ',
      caseSensitive: false,
    );
    final nameLabel = RegExp(
      r'^(?:[\d.)\s-]*)?(?:full\s+name|applicant(?:\x27s|\s+full)?\s+name|account\s+holder(?:\x27s)?\s+name|customer\s+name|name\s+of\s+(?:applicant|customer|account\s+holder)|name|ಪೂರ್ಣ\s*ಹೆಸರು|ಅರ್ಜಿದಾರರ\s*ಹೆಸರು|ಖಾತೆದಾರರ\s*ಹೆಸರು|ಹೆಸರು)\s*[:\-]?\s*(.*)$',
      caseSensitive: false,
    );
    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      if (excludedNameLabel.hasMatch(line)) continue;
      final match = nameLabel.firstMatch(line);
      if (match == null) continue;
      var candidate = match.group(1)!.trim();
      if (_isEmptyOrPlaceholder(candidate) && index + 1 < lines.length) {
        final nextLine = lines[index + 1].trim();
        if (!_looksLikeFieldLabel(nextLine)) {
          candidate = nextLine;
        }
      }
      candidate = candidate
          .replaceAll(RegExp(r'^[|:.\-\s]+'), '')
          .replaceAll(RegExp(r'[_\s]+$'), '')
          .trim();
      if (!_looksLikePersonName(candidate)) continue;
      results['Full name'] = candidate;
      results['Applicant full name'] = candidate;
      results['Account holder name'] = candidate;
      break;
    }

    return results;
  }

  /// Deterministically matches extracted OCR values to form questions
  /// without guessing or filling unrelated fields.
  static Map<String, String> matchExtractedFields(
    List<FormFieldItem> fields,
    Map<String, String> extracted,
  ) {
    final matched = <String, String>{};
    if (fields.isEmpty || extracted.isEmpty) return matched;

    final canonicalExtracted = <String, String>{};
    for (final entry in extracted.entries) {
      final category = _classifyFieldLabel(entry.key);
      if (category != null && entry.value.trim().isNotEmpty) {
        canonicalExtracted.putIfAbsent(category, () => entry.value.trim());
      }
    }

    for (final field in fields) {
      // Never auto-fill multiple-choice option questions or bank branch picker
      // with raw unverified OCR strings unless it's a free-text field.
      if (field.options.isNotEmpty) continue;

      final category = _classifyFieldLabel(field.label);
      if (category == null) continue;

      final rawValue = canonicalExtracted[category];
      if (rawValue == null || rawValue.isEmpty) continue;

      final filtered = filterFieldInput(field, rawValue).trim();
      if (filtered.isEmpty) continue;

      matched[field.label] = filtered;
    }

    return matched;
  }

  static String? _classifyFieldLabel(String rawLabel) {
    final label = rawLabel.toLowerCase().trim();
    if (label.isEmpty) return null;

    // Explicit exclusions so one person's data never fills a different person's
    // or old/previous value field.
    if (label.contains('bank and branch') ||
        label.contains('nominee') ||
        label.contains('ನಾಮಿನಿ') ||
        label.startsWith('old ') ||
        label.contains('father') ||
        label.contains('mother') ||
        label.contains('spouse') ||
        label.contains('email') ||
        label.contains('ಇಮೇಲ್')) {
      return null;
    }

    if (label.contains('aadhaar') ||
        label.contains('aadhar') ||
        label.contains('ಆಧಾರ್')) {
      return 'aadhaar';
    }
    if (RegExp(r'\bpan\b').hasMatch(label) || label.contains('ಪ್ಯಾನ್')) {
      return 'pan';
    }
    if (label.contains('date of birth') ||
        RegExp(r'\bd\.?o\.?b\.?\b').hasMatch(label) ||
        label.contains('birth date') ||
        label.contains('ಹುಟ್ಟಿದ ದಿನಾಂಕ') ||
        label.contains('ಜನ್ಮ ದಿನಾಂಕ')) {
      return 'dob';
    }
    if (label.contains('mobile') ||
        label.contains('phone') ||
        label.contains('contact number') ||
        label.contains('telephone') ||
        label.contains('ಮೊಬೈಲ್') ||
        label.contains('ದೂರವಾಣಿ') ||
        label.contains('ಫೋನ್')) {
      return 'mobile';
    }
    if (label.contains('pin code') ||
        label.contains('pincode') ||
        label.contains('postal code') ||
        label.contains('ಪಿನ್')) {
      return 'pincode';
    }
    if (label.contains('address') || label.contains('ವಿಳಾಸ')) {
      return 'address';
    }
    if (label.contains('name') || label.contains('ಹೆಸರು')) {
      return 'name';
    }
    return null;
  }

  static String? _extractAfterLabel(List<String> lines, RegExp labelRegex) {
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final m = labelRegex.firstMatch(line);
      if (m == null) continue;
      final rest = line.substring(m.end).replaceFirst(RegExp(r'^[\s:.\-]+'), '').trim();
      if (!_isEmptyOrPlaceholder(rest)) {
        return rest;
      }
      if (i + 1 < lines.length) {
        final next = lines[i + 1].trim();
        if (!_looksLikeFieldLabel(next)) {
          return next;
        }
      }
    }
    return null;
  }

  static String? _extractIndianMobile(String text) {
    final m = RegExp(
      r'(?:(?:\+?91[\s-]?)?([6-9]\d{4}[\s-]?\d{5}))\b',
    ).firstMatch(text);
    if (m == null) return null;
    final digits = m.group(1)!.replaceAll(RegExp(r'\D'), '');
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? digits : null;
  }

  static String? _extractAddress(List<String> lines) {
    final addressLabel = RegExp(
      r'^(?:[\d.)\s-]*)?(?:current\s+address|residential\s+address|permanent\s+address|correspondence\s+address|new\s+residential\s+address|address|ವಾಸಸ್ಥಳದ\s*ವಿಳಾಸ|ಪ್ರಸ್ತುತ\s*ವಿಳಾಸ|ವಿಳಾಸ)\s*[:\-]?\s*(.*)$',
      caseSensitive: false,
    );
    for (var i = 0; i < lines.length; i++) {
      final match = addressLabel.firstMatch(lines[i]);
      if (match == null) continue;

      final parts = <String>[];
      final firstPart = match
          .group(1)!
          .replaceAll(RegExp(r'^[|:.\-\s]+'), '')
          .trim();
      if (!_isEmptyOrPlaceholder(firstPart)) {
        parts.add(firstPart);
      }

      for (var j = i + 1; j < lines.length && parts.length < 3; j++) {
        final next = lines[j].trim();
        if (_isEmptyOrPlaceholder(next) || _looksLikeFieldLabel(next)) {
          break;
        }
        parts.add(next);
      }

      final joined = parts.join(', ').replaceAll(RegExp(r'\s+'), ' ').trim();
      if (joined.length >= 5) return joined;
    }
    return null;
  }

  static bool _isEmptyOrPlaceholder(String value) {
    final cleaned = value.replaceAll(RegExp(r'[_.\-\s]+'), '');
    return cleaned.isEmpty;
  }

  static bool _looksLikeFieldLabel(String line) {
    return RegExp(
      r'^(?:[\d.)\s-]*)?(?:name|full\s+name|applicant(?:\s+name)?|mobile(?:\s*(?:no|number))?|phone(?:\s*(?:no|number))?|dob|date\s+of\s+birth|aadhaar(?:\s*(?:no|number))?|aadhar(?:\s*(?:no|number))?|pan(?:\s*(?:no|number|card))?\b|pin(?:\s*code)?|pincode|postal\s*code|email|ifsc|account(?:\s*(?:no|number))?|signature|ಹೆಸರು|ಮೊಬೈಲ್(?:\s*ಸಂಖ್ಯೆ)?|ದೂರವಾಣಿ(?:\s*ಸಂಖ್ಯೆ)?|ಫೋನ್(?:\s*ಸಂಖ್ಯೆ)?|ದಿನಾಂಕ|ಜನ್ಮ\s*ದಿನಾಂಕ|ಹುಟ್ಟಿದ\s*ದಿನಾಂಕ|ಆಧಾರ್(?:\s*ಸಂಖ್ಯೆ)?|ಪ್ಯಾನ್(?:\s*ಸಂಖ್ಯೆ)?|ಪಿನ್(?:\s*ಕೋಡ್)?|ವಿಳಾಸ)\s*[:\-]',
      caseSensitive: false,
    ).hasMatch(line);
  }

  static bool _looksLikePersonName(String value) {
    if (value.length < 2 || value.length > 80) return false;
    if (!RegExp(r'[A-Za-z\u0C80-\u0CFF]').hasMatch(value)) return false;
    return !RegExp(
      r'^(?:government|india|unique identification|date of birth|dob|address|male|female|ವಿಳಾಸ|ಜನ್ಮ ದಿನಾಂಕ|ಹುಟ್ಟಿದ ದಿನಾಂಕ)\b',
      caseSensitive: false,
    ).hasMatch(value);
  }

  /// Finds likely blank-field labels on a photographed bank form.
  ///
  /// OCR is imperfect, so callers must let the user review these labels before
  /// creating questions from them.
  static List<String> extractBankFormFieldLabels(String rawText) {
    final labels = <String>[];
    final seen = <String>{};
    final fieldWords = RegExp(
      r'\b(name|address|account|mobile|phone|date|birth|dob|amount|rupee|rs\.?|pan|aadhaar|aadhar|ifsc|branch|bank|customer|beneficiar|payee|transfer|neft|rtgs|imps|cheque|check|signature|occupation|income|email|city|district|pin|pincode|nominee|purpose|relation|declaration|cash|withdraw|deposit|type)\b|ಹೆಸರು|ವಿಳಾಸ|ಖಾತೆ|ಮೊಬೈಲ್|ದೂರವಾಣಿ|ದಿನಾಂಕ|ಜನ್ಮ|ಮೊತ್ತ|ಬ್ಯಾಂಕ್|ಶಾಖೆ|ಗ್ರಾಹಕ|ಫಲಾನುಭವಿ|ಪಾವತಿದಾರ|ವರ್ಗಾವಣೆ|ಸಹಿ|ಉದ್ಯೋಗ|ಆದಾಯ|ಇಮೇಲ್|ನಗರ|ಜಿಲ್ಲೆ|ಪಿನ್|ನಾಮಿನಿ|ಉದ್ದೇಶ|ಸಂಬಂಧ|ಘೋಷಣೆ|ನಗದು|ಹಿಂಪಡೆಯುವಿಕೆ|ಠೇವಣಿ|ವಿಧ',
      caseSensitive: false,
    );

    for (var line in rawText.split(RegExp(r'[\r\n]+'))) {
      line = line.trim().replaceAll(RegExp(r'^[\s\d.)-]+'), '');
      if (line.isEmpty) continue;

      // A colon usually separates a printed field label from its filled value.
      if (line.contains(':')) line = line.split(':').first;
      line = line
          .replaceAll(RegExp(r'[_\.]{2,}.*$'), '')
          .replaceAll(RegExp(r'\s*[._-]+\s*$'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      if (line.length < 3 || line.length > 64) continue;
      if (!RegExp(r'[A-Za-z\u0C80-\u0CFF]').hasMatch(line)) continue;
      if (!fieldWords.hasMatch(line)) continue;
      if (RegExp(
        r'^(?:page|date of issue|branch address|terms|instructions)\b',
        caseSensitive: false,
      ).hasMatch(line)) {
        continue;
      }

      final label = line.replaceAll(RegExp(r'[:;,*]+$'), '').trim();
      final key = label.toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9\u0C80-\u0CFF]'),
        '',
      );
      if (key.length < 3 || !seen.add(key)) continue;
      labels.add(label);
      if (labels.length >= 24) break;
    }
    return labels;
  }
}
