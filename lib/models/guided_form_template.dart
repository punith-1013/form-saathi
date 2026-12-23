import 'package:flutter/services.dart';

/// A single guided section step mapped onto a scanned form image
/// using normalized coordinates (`0.0` to `1.0`) relative to the image size.
class FormSectionStep {
  const FormSectionStep({
    required this.id,
    required this.order,
    required this.titleEn,
    required this.titleKn,
    required this.instructionEn,
    required this.instructionKn,
    required this.hintEn,
    required this.hintKn,
    required this.exampleEn,
    required this.exampleKn,
    required this.placeholderEn,
    required this.placeholderKn,
    required this.normalizedRect,
    this.keyboardType = TextInputType.text,
    this.isRequired = true,
    this.catalogueFieldLabel,
  });

  final String id;
  final int order;
  final String titleEn;
  final String titleKn;
  final String instructionEn;
  final String instructionKn;
  final String hintEn;
  final String hintKn;
  final String exampleEn;
  final String exampleKn;
  final String placeholderEn;
  final String placeholderKn;

  /// Normalized bounding box (`left, top, right, bottom` each in `0.0..1.0`).
  final Rect normalizedRect;
  final TextInputType keyboardType;
  final bool isRequired;

  /// Optional label mapping into an existing `FormCatalogueItem` field
  /// when saving drafts or exporting PDFs.
  final String? catalogueFieldLabel;

  String title(String lang) => lang == 'kn' ? titleKn : titleEn;
  String instruction(String lang) =>
      lang == 'kn' ? instructionKn : instructionEn;
  String hint(String lang) => lang == 'kn' ? hintKn : hintEn;
  String example(String lang) => lang == 'kn' ? exampleKn : exampleEn;
  String placeholder(String lang) =>
      lang == 'kn' ? placeholderKn : placeholderEn;

  FormSectionStep copyWith({
    String? titleEn,
    String? titleKn,
    String? instructionEn,
    String? instructionKn,
    Rect? normalizedRect,
  }) {
    return FormSectionStep(
      id: id,
      order: order,
      titleEn: titleEn ?? this.titleEn,
      titleKn: titleKn ?? this.titleKn,
      instructionEn: instructionEn ?? this.instructionEn,
      instructionKn: instructionKn ?? this.instructionKn,
      hintEn: hintEn,
      hintKn: hintKn,
      exampleEn: exampleEn,
      exampleKn: exampleKn,
      placeholderEn: placeholderEn,
      placeholderKn: placeholderKn,
      normalizedRect: normalizedRect ?? this.normalizedRect,
      keyboardType: keyboardType,
      isRequired: isRequired,
      catalogueFieldLabel: catalogueFieldLabel,
    );
  }
}

/// A structured form template with keyword rules and normalized section steps.
class FormTemplate {
  const FormTemplate({
    required this.id,
    required this.nameEn,
    required this.nameKn,
    required this.shortNameEn,
    required this.shortNameKn,
    required this.keywords,
    required this.steps,
    this.institutionKeywords = const [],
    this.catalogueFormTitle,
    this.isFallbackGenerated = false,
  });

  final String id;
  final String nameEn;
  final String nameKn;
  final String shortNameEn;
  final String shortNameKn;
  final List<String> keywords;

  /// At least one keyword from this list must match in OCR text before this
  /// template can be auto-selected. Prevents generic words like
  /// "savings account" from falsely matching another bank's form (e.g. HDFC).
  final List<String> institutionKeywords;
  final List<FormSectionStep> steps;

  /// Matches `FormCatalogueItem.title` in `lib/data/form_catalogue_data.dart`.
  final String? catalogueFormTitle;
  final bool isFallbackGenerated;

  String name(String lang) => lang == 'kn' ? nameKn : nameEn;
  String shortName(String lang) => lang == 'kn' ? shortNameKn : shortNameEn;
}
