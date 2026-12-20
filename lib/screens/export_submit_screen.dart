import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/letter_generator_service.dart';
import '../services/pdf_export_service.dart';
import '../services/voice_service.dart';
import 'home_screen.dart';
import 'filled_form_preview.dart';
import 'filled_pdf_preview_screen.dart';

/// Screen guiding user on PDF generation, printing, and submission next steps,
/// with the full formal application letter preview and copy tools.
class ExportSubmitScreen extends StatefulWidget {
  const ExportSubmitScreen({
    super.key,
    required this.form,
    required this.answers,
  });

  final FormCatalogueItem form;
  final Map<String, String> answers;

  @override
  State<ExportSubmitScreen> createState() => _ExportSubmitScreenState();
}

class _ExportSubmitScreenState extends State<ExportSubmitScreen> {
  bool _isGeneratingPdf = false;
  bool _isLetterExpanded = false;

  Future<void> _sharePdf() async {
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await PdfExportService.buildDraftPdf(
        form: widget.form,
        answers: widget.answers,
        language: appLanguageNotifier.value,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              FilledPdfPreviewScreen(bytes: bytes, title: widget.form.title),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('Could not create the PDF. Please try again.')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _printPdf() async {
    setState(() => _isGeneratingPdf = true);
    try {
      await PdfExportService.printPdf(
        form: widget.form,
        answers: widget.answers,
        language: appLanguageNotifier.value,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('Could not open printing. Please try again.')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
        final isHigh = a11y.isHighContrast;
        final isDark = a11y.isDarkMode && !isHigh;
        final bg = isHigh
            ? Colors.white
            : isDark
            ? const Color(0xFF101817)
            : kPaper;
        final cardColor = isHigh
            ? const Color(0xFFF0F0F0)
            : isDark
            ? const Color(0xFF1C2928)
            : Colors.white;
        final textCol = isHigh
            ? Colors.black
            : isDark
            ? const Color(0xFFE7F2F0)
            : kInk;
        final primary = isHigh
            ? kHighContrastPrimary
            : isDark
            ? const Color(0xFF72D8CB)
            : kTeal;
        final isKn = appLanguageNotifier.value == 'kn';

        final letterText = LetterGeneratorService.generateLetter(
          form: widget.form,
          answers: widget.answers,
          language: appLanguageNotifier.value,
        );

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: bg,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).pop(),
              tooltip: t('Draft Review'),
            ),
            title: Text(
              t('Export & Submit Guide'),
              style: TextStyle(
                color: textCol,
                fontSize: 18 * a11y.textScale,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Success Badge
                Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: kMint,
                      shape: BoxShape.circle,
                      border: isHigh
                          ? Border.all(color: Colors.black, width: 2)
                          : null,
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: primary,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  t('Your form draft is ready!'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22 * a11y.textScale,
                    fontWeight: FontWeight.bold,
                    color: textCol,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t('Your completed sample form is ready to review or export.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13 * a11y.textScale,
                    color: isHigh ? Colors.black87 : kMuted,
                  ),
                ),
                const SizedBox(height: 16),

                FilledFormPreview(
                  form: widget.form,
                  answers: widget.answers,
                  textColor: textCol,
                  surfaceColor: cardColor,
                  accentColor: primary,
                  textScale: a11y.textScale,
                  highContrast: isHigh,
                ),
                const SizedBox(height: 16),

                // Trust & Safety Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isHigh
                        ? const Color(0xFFFFEBEE)
                        : const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isHigh ? Colors.black : const Color(0xFFF59E0B),
                      width: isHigh ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFFB45309),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t(
                            'Draft Only — Not an Official Submission or Eligibility Guarantee',
                          ),
                          style: TextStyle(
                            fontSize: 12 * a11y.textScale,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF92400E),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ==========================================
                // FORMAL APPLICATION LETTER CARD
                // ==========================================
                Card(
                  color: cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: isHigh
                        ? const BorderSide(color: Colors.black, width: 2)
                        : BorderSide.none,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.mark_email_read_rounded,
                              color: primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isKn
                                    ? 'ಅಂತಿಮ ಅರ್ಜಿ / ಮನವಿ ಪತ್ರ'
                                    : 'Formal Application Letter',
                                style: TextStyle(
                                  fontSize: 15 * a11y.textScale,
                                  fontWeight: FontWeight.bold,
                                  color: textCol,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.volume_up_rounded,
                                size: 20,
                              ),
                              color: primary,
                              tooltip: t('Read this option aloud'),
                              onPressed: () {
                                VoiceService.instance.speak(
                                  letterText,
                                  language: appLanguageNotifier.value,
                                  onMissingVoice: (message) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(t(message))),
                                    );
                                  },
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, size: 20),
                              color: primary,
                              tooltip: isKn ? 'ಪತ್ರ ನಕಲಿಸಿ' : 'Copy Letter',
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: letterText),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isKn ? 'ಮನವಿ ಪತ್ರವನ್ನು ನಕಲಿಸಲಾಗಿದೆ!' : 'Application letter copied to clipboard!',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                _isLetterExpanded
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                              ),
                              onPressed: () => setState(
                                () => _isLetterExpanded = !_isLetterExpanded,
                              ),
                            ),
                          ],
                        ),
                        if (_isLetterExpanded) ...[
                          const Divider(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isHigh
                                  ? Colors.white
                                  : const Color(0xFFF7FBF9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isHigh
                                    ? Colors.black
                                    : const Color(0xFFD5E8E2),
                              ),
                            ),
                            child: SelectableText(
                              letterText,
                              style: TextStyle(
                                fontSize: 12.5 * a11y.textScale,
                                height: 1.45,
                                color: textCol,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Download / Share PDF Button
                Semantics(
                  button: true,
                  label: t('Preview / Share filled PDF'),
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _isGeneratingPdf
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.share_rounded),
                      label: Text(
                        t('Preview / Share filled PDF'),
                        style: TextStyle(
                          fontSize: 15 * a11y.textScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _isGeneratingPdf ? null : _sharePdf,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Print PDF Button
                Semantics(
                  button: true,
                  label: t('Print PDF'),
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isHigh ? Colors.black : primary,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.print_rounded),
                      label: Text(
                        t('Print PDF'),
                        style: TextStyle(
                          fontSize: 15 * a11y.textScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _isGeneratingPdf ? null : _printPdf,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Next Steps Guidance Card
                Card(
                  color: cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.directions_walk_rounded,
                              color: primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t('Submission Guidance'),
                              style: TextStyle(
                                fontSize: 16 * a11y.textScale,
                                fontWeight: FontWeight.bold,
                                color: textCol,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t(
                            'Print or carry this draft with required documents to your local Bangalore One / Karnataka One center, Grama One center, or Bank branch.',
                          ),
                          style: TextStyle(
                            fontSize: 13 * a11y.textScale,
                            color: textCol,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '• ${t('Official Source:')} ${widget.form.officialSourceUrl}',
                          style: TextStyle(
                            fontSize: 12 * a11y.textScale,
                            color: isHigh ? Colors.black87 : kMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '• ${t('Last checked:')} ${widget.form.lastCheckedDate}',
                          style: TextStyle(
                            fontSize: 12 * a11y.textScale,
                            color: isHigh ? Colors.black87 : kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Return to Home
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  child: Text(
                    t('Return to home'),
                    style: TextStyle(
                      fontSize: 15 * a11y.textScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
