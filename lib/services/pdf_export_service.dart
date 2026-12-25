import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart' as pdfcore;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../models/bank_form_template.dart';
import '../models/form_preview_layout.dart';
import 'letter_generator_service.dart';

/// PDF export and printing service with Kannada Unicode font embedding,
/// formal application letter, and safety disclaimers.
class PdfExportService {
  static pw.Font? _kannadaFont;

  /// Loads the bundled Kannada font to support both Kannada & English in PDF.
  static Future<pw.Font> _loadFont() async {
    if (_kannadaFont != null) return _kannadaFont!;
    try {
      final fontData = await rootBundle.load(
        'assets/fonts/NotoSansKannada.ttf',
      );
      _kannadaFont = pw.Font.ttf(fontData);
      return _kannadaFont!;
    } catch (_) {
      return pw.Font.helvetica();
    }
  }

  /// Builds a complete PDF document for the draft including the formal letter.
  static Future<Uint8List> buildDraftPdf({
    required FormCatalogueItem form,
    required Map<String, String> answers,
    required String language,
    BankFormTemplate? selectedBankTemplate,
  }) async {
    final pdf = pw.Document();
    final customFont = await _loadFont();
    final bankTemplate =
        selectedBankTemplate ?? BankFormTemplates.resolve(form, answers);
    if (bankTemplate != null) {
      return _buildBankSourcePdf(bankTemplate, form, answers, customFont);
    }

    final theme = pw.ThemeData.withFont(
      base: customFont,
      bold: customFont,
      italic: customFont,
      boldItalic: customFont,
    );

    final titleStyle = pw.TextStyle(
      font: customFont,
      fontSize: 15,
      fontWeight: pw.FontWeight.bold,
      color: pdfcore.PdfColor.fromHex('#173A3B'),
    );

    final labelStyle = pw.TextStyle(
      font: customFont,
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
      color: pdfcore.PdfColor.fromHex('#087E78'),
    );

    final bodyStyle = pw.TextStyle(
      font: customFont,
      fontSize: 9,
      color: pdfcore.PdfColor.fromHex('#173A3B'),
      lineSpacing: 1.4,
    );

    final bannerStyle = pw.TextStyle(
      font: customFont,
      fontSize: 8.5,
      fontWeight: pw.FontWeight.bold,
      color: pdfcore.PdfColor.fromHex('#78350F'),
    );

    final disclaimerStyle = pw.TextStyle(
      font: customFont,
      fontSize: 7.5,
      color: pdfcore.PdfColor.fromHex('#555555'),
      lineSpacing: 1.3,
    );

    final letterText = LetterGeneratorService.generateLetter(
      form: form,
      answers: answers,
      language: language,
    );

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: theme,
          margin: const pw.EdgeInsets.all(26),
        ),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'FormSaathi · ${t('Draft Review')}',
                  style: pw.TextStyle(
                    font: customFont,
                    fontSize: 9,
                    color: pdfcore.PdfColor.fromHex('#667777'),
                  ),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: pw.TextStyle(
                    font: customFont,
                    fontSize: 8,
                    color: pdfcore.PdfColor.fromHex('#667777'),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: pw.BoxDecoration(
                color: pdfcore.PdfColor.fromHex('#FEF3C7'),
                border: pw.Border.all(
                  color: pdfcore.PdfColor.fromHex('#F59E0B'),
                  width: 0.8,
                ),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                t(
                  'Draft Only — Not an Official Submission or Eligibility Guarantee',
                ),
                style: bannerStyle,
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Divider(
              color: pdfcore.PdfColor.fromHex('#CBD5E1'),
              thickness: 0.5,
            ),
            pw.SizedBox(height: 3),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    form.officialSourceUrl.isNotEmpty
                        ? '${t('Official Source:')} ${form.officialSourceUrl} | ${t('Last checked:')} ${form.lastCheckedDate}'
                        : form.category == 'Banking'
                        ? t(
                            'FormSaathi sample form; not an official bank document or submission.',
                          )
                        : '',
                    style: disclaimerStyle,
                  ),
                ),
                pw.Text(
                  'Generated on ${DateTime.now().toLocal().toString().split('.').first}',
                  style: disclaimerStyle,
                ),
              ],
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              t(
                'Draft Only — Not an Official Submission or Eligibility Guarantee',
              ),
              style: pw.TextStyle(
                font: customFont,
                fontSize: 7,
                color: pdfcore.PdfColor.fromHex('#92400E'),
              ),
            ),
          ],
        ),
        build: (context) => [
          // Header info
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(t(form.title), style: titleStyle),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      t(form.summary),
                      style: pw.TextStyle(
                        font: customFont,
                        fontSize: 8.5,
                        color: pdfcore.PdfColor.fromHex('#667777'),
                      ),
                    ),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 3,
                ),
                decoration: pw.BoxDecoration(
                  color: pdfcore.PdfColor.fromHex('#E5F4EF'),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text(
                  t(form.category),
                  style: pw.TextStyle(
                    font: customFont,
                    fontSize: 8,
                    color: pdfcore.PdfColor.fromHex('#087E78'),
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),

          // Filled form comes first, using the same sections as the review screen.
          for (final section in formPreviewSections(form)) ...[
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(6),
              color: pdfcore.PdfColor.fromHex('#E5F4EF'),
              child: pw.Text(t(section.title), style: labelStyle),
            ),
            pw.SizedBox(height: 4),
            pw.Table(
              border: pw.TableBorder.all(
                color: pdfcore.PdfColor.fromHex('#B8CDC8'),
                width: 0.7,
              ),
              columnWidths: {
                0: const pw.FlexColumnWidth(),
                1: const pw.FlexColumnWidth(),
              },
              children: [
                for (var i = 0; i < section.fields.length; i += 2)
                  pw.TableRow(
                    children: [
                      for (var j = 0; j < 2; j++)
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(7),
                          child: i + j < section.fields.length
                              ? pw.Column(
                                  crossAxisAlignment:
                                      pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text(
                                      t(section.fields[i + j].field.label),
                                      style: disclaimerStyle,
                                    ),
                                    pw.SizedBox(height: 4),
                                    pw.Text(
                                      answers[section.fields[i + j].field.label]
                                                  ?.trim()
                                                  .isNotEmpty ==
                                              true
                                          ? answers[section
                                                .fields[i + j]
                                                .field
                                                .label]!
                                          : '—',
                                      style: bodyStyle,
                                    ),
                                  ],
                                )
                              : pw.SizedBox(),
                        ),
                    ],
                  ),
              ],
            ),
            pw.SizedBox(height: 10),
          ],
          pw.Row(
            children: [
              for (final label in ['Applicant signature', 'Date']) ...[
                if (label == 'Date') pw.SizedBox(width: 28),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.SizedBox(height: 18),
                      pw.Divider(color: pdfcore.PdfColor.fromHex('#78908A')),
                      pw.Text(t(label), style: disclaimerStyle),
                    ],
                  ),
                ),
              ],
            ],
          ),
          pw.SizedBox(height: 14),
          // Supporting letter
          pw.Text(
            language == 'kn'
                ? 'ಅರ್ಜಿ / ಮನವಿ ಪತ್ರ'
                : 'Formal Application Letter',
            style: labelStyle,
          ),
          pw.SizedBox(height: 4),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: pdfcore.PdfColor.fromHex('#DCE7E3')),
              color: pdfcore.PdfColor.fromHex('#FAFCFA'),
            ),
            child: pw.Text(letterText, style: bodyStyle),
          ),
          pw.SizedBox(height: 14),
          // 3. Required Documents Checklist
          pw.Text(t('Bring these documents'), style: labelStyle),
          pw.SizedBox(height: 6),
          ...form.documents.map(
            (doc) => pw.Container(
              width: double.infinity,
              margin: const pw.EdgeInsets.only(bottom: 5),
              padding: const pw.EdgeInsets.all(7),
              decoration: pw.BoxDecoration(
                color: pdfcore.PdfColor.fromHex('#F2F7F4'),
                border: pw.Border.all(
                  color: pdfcore.PdfColor.fromHex('#D1E7DD'),
                  width: 0.5,
                ),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    t(doc.name),
                    style: pw.TextStyle(
                      font: customFont,
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    '${t('ORIGINAL')}: ${t(doc.original)}  |  ${t('PHOTOCOPY')}: ${t(doc.copy)}',
                    style: pw.TextStyle(
                      font: customFont,
                      fontSize: 8,
                      color: pdfcore.PdfColor.fromHex('#334155'),
                    ),
                  ),
                  if (doc.note.isNotEmpty) ...[
                    pw.SizedBox(height: 2),
                    pw.Text(
                      t(doc.note),
                      style: pw.TextStyle(
                        font: customFont,
                        fontSize: 7.5,
                        fontStyle: pw.FontStyle.italic,
                        color: pdfcore.PdfColor.fromHex('#64748B'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 10),

          // 4. Submission Guidance
          pw.Container(
            padding: const pw.EdgeInsets.all(7),
            decoration: pw.BoxDecoration(
              color: pdfcore.PdfColor.fromHex('#F8FAFC'),
              border: pw.Border.all(
                color: pdfcore.PdfColor.fromHex('#CBD5E1'),
                width: 0.5,
              ),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  t('What to do next'),
                  style: pw.TextStyle(
                    font: customFont,
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  t(
                    'Print or carry this draft with required documents to your local Bangalore One / Karnataka One center, Grama One center, or Bank branch.',
                  ),
                  style: disclaimerStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  /// Export the same source pages and field positions shown in the preview.
  static Future<Uint8List> _buildBankSourcePdf(
    BankFormTemplate template,
    FormCatalogueItem form,
    Map<String, String> answers,
    pw.Font font,
  ) async {
    final document = pw.Document();
    final width = template.imageWidth * .6;
    final imageHeight = template.imageHeight * .6;
    const bannerHeight = 22.0;
    for (var page = 0; page < template.pages; page++) {
      final data = await rootBundle.load(template.imagePath(page));
      final image = pw.MemoryImage(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      document.addPage(
        pw.Page(
          pageFormat: pdfcore.PdfPageFormat(width, imageHeight + bannerHeight),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Column(
            children: [
              pw.Container(
                height: bannerHeight,
                width: width,
                alignment: pw.Alignment.center,
                child: pw.Text(
                  'FormSaathi - Draft preview only | ${template.bank} | Page ${page + 1}',
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),
              ),
              pw.SizedBox(
                width: width,
                height: imageHeight,
                child: pw.Stack(
                  children: [
                    pw.Positioned.fill(
                      child: pw.Image(image, fit: pw.BoxFit.fill),
                    ),
                    for (final slot in template.slots.where(
                      (s) => s.page == page,
                    ))
                      if (template.valueFor(slot.key, answers).isNotEmpty)
                        pw.Positioned(
                          left: slot.x * .6,
                          top: slot.y * .6,
                          child: pw.SizedBox(
                            width: slot.width * .6,
                            height: slot.height * .6,
                            child: pw.FittedBox(
                              fit: pw.BoxFit.scaleDown,
                              alignment: slot.isMark
                                  ? pw.Alignment.center
                                  : pw.Alignment.centerLeft,
                              child: pw.Text(
                                slot.preserveCase
                                    ? template.valueFor(slot.key, answers)
                                    : template
                                          .valueFor(slot.key, answers)
                                          .toUpperCase(),
                                style: pw.TextStyle(
                                  font: font,
                                  fontSize: slot.height * .6 * .72,
                                  color: pdfcore.PdfColor.fromHex('#142A4C'),
                                ),
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final unplaced = template.unplacedAnswers(form, answers);
    if (unplaced.isNotEmpty) {
      document.addPage(
        pw.MultiPage(
          pageFormat: pdfcore.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (_) => [
            pw.Text(
              'FormSaathi - Additional collected details',
              style: pw.TextStyle(
                font: font,
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'These answers have no mapped position on the source form. Review them with the bank.',
              style: pw.TextStyle(font: font, fontSize: 10),
            ),
            pw.SizedBox(height: 12),
            for (final entry in unplaced.entries) ...[
              pw.Text(
                entry.key,
                style: pw.TextStyle(
                  font: font,
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                entry.value,
                style: pw.TextStyle(font: font, fontSize: 10),
              ),
              pw.SizedBox(height: 8),
            ],
          ],
        ),
      );
    }
    return document.save();
  }

  /// Share the exact bytes displayed in the PDF preview.
  static Future<bool> sharePreparedPdf(Uint8List bytes, String title) {
    final safeTitle = title.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    final version = DateTime.now().microsecondsSinceEpoch;
    return Printing.sharePdf(
      bytes: bytes,
      filename: 'FormSaathi_${safeTitle}_Filled_$version.pdf',
    );
  }

  static Future<void> sharePdf({
    required FormCatalogueItem form,
    required Map<String, String> answers,
    required String language,
  }) async {
    final bytes = await buildDraftPdf(
      form: form,
      answers: answers,
      language: language,
    );
    await sharePreparedPdf(bytes, form.title);
  }

  static Future<void> printPdf({
    required FormCatalogueItem form,
    required Map<String, String> answers,
    required String language,
  }) async {
    final bytes = await buildDraftPdf(
      form: form,
      answers: answers,
      language: language,
    );
    await Printing.layoutPdf(
      name: 'FormSaathi_${form.title}',
      onLayout: (_) async => bytes,
    );
  }
}
