import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/external_link_service.dart';
import '../services/letter_generator_service.dart';
import '../services/voice_service.dart';
import 'conversation_flow_screen.dart';
import 'export_submit_screen.dart';
import 'filled_form_preview.dart';

/// Review the filled form, supporting letter, and document checklist.
class DraftReviewScreen extends StatelessWidget {
  const DraftReviewScreen({
    super.key,
    required this.form,
    required this.answers,
  });

  final FormCatalogueItem form;
  final Map<String, String> answers;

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

        // Check if any required field is invalid or missing
        bool hasErrors = false;
        for (final field in form.fields) {
          final ans = answers[field.label] ?? '';
          final validation = field.validate(
            ans,
            answers,
            appLanguageNotifier.value,
          );
          if (!validation.isValid) {
            hasErrors = true;
            break;
          }
        }

        final letterText = LetterGeneratorService.generateLetter(
          form: form,
          answers: answers,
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
              tooltip: t('Home'),
            ),
            title: Text(
              t('Draft Review'),
              style: TextStyle(
                color: textCol,
                fontSize: 18 * a11y.textScale,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Mandatory Trust & Safety Banner
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isHigh
                                ? const Color(0xFFFFEBEE)
                                : const Color(0xFFFFF3CD),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isHigh
                                  ? Colors.black
                                  : const Color(0xFFF59E0B),
                              width: isHigh ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: Color(0xFFB45309),
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  t(
                                    'Draft Only — Not an Official Submission or Eligibility Guarantee',
                                  ),
                                  style: TextStyle(
                                    fontSize: 13 * a11y.textScale,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF92400E),
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        FilledFormPreview(
                          form: form,
                          answers: answers,
                          textColor: textCol,
                          surfaceColor: cardColor,
                          accentColor: primary,
                          textScale: a11y.textScale,
                          highContrast: isHigh,
                          onEdit: (index) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ConversationFlowScreen(
                                  form: form,
                                  initialAnswers: answers,
                                  initialIndex: index,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        if (form.isPublicService && form.officialSourceUrl.isNotEmpty) ...[
                          TextButton.icon(
                            onPressed: () async {
                              final opened = await ExternalLinkService.open(form.officialSourceUrl);
                              if (!opened && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(t('Could not open the link.'))),
                                );
                              }
                            },
                            icon: const Icon(Icons.open_in_new_rounded),
                            label: Text(t('Open official source')),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Card(
                          color: cardColor,
                          child: ExpansionTile(
                            title: Text(t('Formal Application Letter')),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    SelectableText(
                                      letterText,
                                      style: TextStyle(
                                        color: textCol,
                                        fontSize: 13 * a11y.textScale,
                                        height: 1.5,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.volume_up_rounded, color: primary),
                                          tooltip: t('Read this option aloud'),
                                          onPressed: () {
                                            VoiceService.instance.speak(
                                              letterText,
                                              language: appLanguageNotifier.value,
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.copy_rounded, color: primary),
                                          tooltip: t('Copy Letter'),
                                          onPressed: () async {
                                            await Clipboard.setData(ClipboardData(text: letterText));
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(t('Letter copied.'))),
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Required Documents reminder
                        Text(
                          t('Bring these documents'),
                          style: TextStyle(
                            fontSize: 15 * a11y.textScale,
                            fontWeight: FontWeight.bold,
                            color: textCol,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...form.documents.map(
                          (doc) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 16,
                                  color: primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${t(doc.name)} (${t(doc.copy)})',
                                    style: TextStyle(
                                      fontSize: 13 * a11y.textScale,
                                      color: textCol,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Bottom Export Button
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor,
                    border: Border(
                      top: BorderSide(
                        color: isHigh ? Colors.black : Colors.grey.shade300,
                        width: isHigh ? 1.5 : 0.8,
                      ),
                    ),
                  ),
                  child: SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        if (hasErrors) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red.shade800,
                              content: Text(
                                t(
                                  'Please correct invalid answers marked in red before exporting.',
                                ),
                              ),
                            ),
                          );
                          return;
                        }

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ExportSubmitScreen(
                              form: form,
                              answers: answers,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        t('Export & Submit Guide'),
                        style: TextStyle(
                          fontSize: 16 * a11y.textScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
