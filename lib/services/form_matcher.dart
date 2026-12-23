import 'dart:ui';

import '../data/guided_form_templates.dart';
import '../models/guided_form_template.dart';

/// Result returned by [FormMatcher.matchOcrText].
class FormMatchResult {
  const FormMatchResult({
    required this.template,
    required this.confidence,
    required this.matchedKeywords,
    required this.isAutoDetected,
  });

  final FormTemplate template;
  final double confidence;
  final List<String> matchedKeywords;
  final bool isAutoDetected;
}

/// Keyword-based form identifier and BoxFit.contain coordinate mapper.
class FormMatcher {
  FormMatcher._();

  static const List<MapEntry<String, String>> _knownBanks = [
    MapEntry('hdfc', 'HDFC Bank'),
    MapEntry('icici', 'ICICI Bank'),
    MapEntry('axis bank', 'Axis Bank'),
    MapEntry('utib', 'Axis Bank'),
    MapEntry('kotak', 'Kotak Mahindra Bank'),
    MapEntry('bank of baroda', 'Bank of Baroda'),
    MapEntry('barb', 'Bank of Baroda'),
    MapEntry('punjab national', 'PNB'),
    MapEntry('pnb', 'PNB'),
    MapEntry('union bank', 'Union Bank'),
    MapEntry('bank of india', 'Bank of India'),
    MapEntry('indian bank', 'Indian Bank'),
    MapEntry('idfc', 'IDFC FIRST Bank'),
    MapEntry('indusind', 'IndusInd Bank'),
    MapEntry('yes bank', 'Yes Bank'),
    MapEntry('karnataka bank', 'Karnataka Bank'),
    MapEntry('federal bank', 'Federal Bank'),
    MapEntry('canara', 'Canara Bank'),
    MapEntry('cnrb', 'Canara Bank'),
    MapEntry('state bank of india', 'SBI'),
    MapEntry('sbin', 'SBI'),
    MapEntry('sbi', 'SBI'),
  ];

  /// Detects a bank name from OCR text so unrecognized banks (e.g. HDFC)
  /// are reported honestly instead of being mislabeled as Canara/SBI.
  static String? detectBankName(String ocrText) {
    final normalizedText = ocrText.toLowerCase();
    for (final entry in _knownBanks) {
      if (normalizedText.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Matches extracted OCR text against known structured templates.
  /// Enforces `institutionKeywords` so generic phrases like "savings account"
  /// or "account opening" never falsely match another bank's form.
  static FormMatchResult? matchOcrText(
    String ocrText, {
    List<FormTemplate>? templates,
    double minConfidence = 0.25,
  }) {
    final normalizedText = ocrText.toLowerCase();
    if (normalizedText.trim().isEmpty) return null;

    final list = templates ?? guidedFormTemplates;
    FormMatchResult? best;

    for (final template in list) {
      if (template.keywords.isEmpty) continue;

      // Require at least one institution-specific keyword match when defined.
      if (template.institutionKeywords.isNotEmpty) {
        final hasInstitution = template.institutionKeywords.any(
          (kw) => normalizedText.contains(kw.toLowerCase()),
        );
        if (!hasInstitution) continue;
      }

      final hits = <String>[];
      for (final keyword in template.keywords) {
        if (normalizedText.contains(keyword.toLowerCase())) {
          hits.add(keyword);
        }
      }
      if (hits.isEmpty) continue;

      final score = (hits.length / (template.keywords.length * 0.5))
          .clamp(0.0, 1.0);
      if (score >= minConfidence && (best == null || score > best.confidence)) {
        best = FormMatchResult(
          template: template,
          confidence: score,
          matchedKeywords: hits,
          isAutoDetected: true,
        );
      }
    }

    return best;
  }

  /// Computes the exact displayed rectangle of an image rendered with
  /// [BoxFit.contain] inside [containerSize].
  static Rect computeContainedImageRect({
    required Size containerSize,
    required Size imageSize,
  }) {
    if (containerSize.isEmpty || imageSize.isEmpty) {
      return Offset.zero & containerSize;
    }

    final containerAspect = containerSize.width / containerSize.height;
    final imageAspect = imageSize.width / imageSize.height;

    double width;
    double height;
    if (imageAspect > containerAspect) {
      width = containerSize.width;
      height = width / imageAspect;
    } else {
      height = containerSize.height;
      width = height * imageAspect;
    }

    final left = (containerSize.width - width) / 2;
    final top = (containerSize.height - height) / 2;
    return Rect.fromLTWH(left, top, width, height);
  }

  /// Maps a normalized `[0..1]` rect onto screen coordinates inside [imageRect].
  static Rect denormalizeRect(Rect normalized, Rect imageRect) {
    return Rect.fromLTRB(
      imageRect.left + normalized.left * imageRect.width,
      imageRect.top + normalized.top * imageRect.height,
      imageRect.left + normalized.right * imageRect.width,
      imageRect.top + normalized.bottom * imageRect.height,
    );
  }
}
