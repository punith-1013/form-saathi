import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/letter_generator_service.dart';
import '../services/voice_service.dart';
import 'conversation_flow_screen.dart';
import 'export_submit_screen.dart';

/// Draft review screen letting users review their formal application letter,
/// all prepared responses, and document requirements before PDF export.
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
        final isKn = appLanguageNotifier.value == 'kn';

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

                        // Official Source & Last Checked Card
                        Card(
                          color: cardColor,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.link_rounded,
                                      color: primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      t('Official Source:'),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12 * a11y.textScale,
                                        color: textCol,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                SelectableText(
                                  form.officialSourceUrl,
                                  style: TextStyle(
                                    fontSize: 12 * a11y.textScale,
                                    color: primary,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${t('Last checked:')} ${form.lastCheckedDate}',
                                  style: TextStyle(
                                    fontSize: 12 * a11y.textScale,
                                    color: isHigh ? Colors.black87 : kMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ==========================================
                        // 1. FORMAL APPLICATION LETTER (Requested by user)
                        // ==========================================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                isKn
                                    ? 'ಅರ್ಜಿ / ಮನವಿ ಪತ್ರ'
                                    : 'Formal Application Letter',
                                style: TextStyle(
                                  fontSize: 16 * a11y.textScale,
                                  fontWeight: FontWeight.bold,
                                  color: textCol,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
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
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(t(message))),
                                        );
                                      },
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    size: 20,
                                  ),
                                  color: primary,
                                  tooltip: isKn ? 'ಪತ್ರ ನಕಲಿಸಿ' : 'Copy Letter',
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: letterText),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isKn
                                                ? 'ಮನವಿ ಪತ್ರವನ್ನು ನಕಲಿಸಲಾಗಿದೆ!'
                                                : 'Application letter copied to clipboard!',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isHigh
                                ? Colors.white
                                : const Color(0xFFFBFDFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isHigh
                                  ? Colors.black
                                  : const Color(0xFFCCE3DC),
                              width: isHigh ? 2 : 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: SelectableText(
                            letterText,
                            style: TextStyle(
                              fontSize: 13 * a11y.textScale,
                              color: textCol,
                              height: 1.5,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ==========================================
                        // 2. ALL INFORMATION FILLED TABLE
                        // ==========================================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              t('Prepared responses'),
                              style: TextStyle(
                                fontSize: 16 * a11y.textScale,
                                fontWeight: FontWeight.bold,
                                color: textCol,
                              ),
                            ),
                            Text(
                              '${answers.length}/${form.fields.length} ${t('answered')}',
                              style: TextStyle(
                                fontSize: 12 * a11y.textScale,
                                color: primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t(
                            'Tap any field to modify your answers before final export.',
                          ),
                          style: TextStyle(
                            fontSize: 12 * a11y.textScale,
                            color: isHigh ? Colors.black87 : kMuted,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Form Fields and Responses Cards
                        ...form.fields.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final field = entry.value;
                          final answer = answers[field.label] ?? '';
                          final validation = field.validate(
                            answer,
                            answers,
                            appLanguageNotifier.value,
                          );
                          final isValid = validation.isValid;

                          return Semantics(
                            button: true,
                            label:
                                '${field.label}: ${answer.isEmpty ? 'Not answered' : answer}. Tap to edit.',
                            child: Card(
                              color: cardColor,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isValid
                                      ? (isHigh
                                            ? Colors.black
                                            : Colors.grey.shade300)
                                      : Colors.red,
                                  width: isValid ? 1 : 1.5,
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ConversationFlowScreen(
                                        form: form,
                                        initialAnswers: answers,
                                        initialIndex: idx,
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              t(field.label),
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14 * a11y.textScale,
                                                color: textCol,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              answer.isEmpty
                                                  ? t('Not answered')
                                                  : answer,
                                              style: TextStyle(
                                                fontSize: 14 * a11y.textScale,
                                                color: answer.isEmpty
                                                    ? Colors.grey
                                                    : textCol,
                                              ),
                                            ),
                                            if (!isValid) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                validation.errorMessage ??
                                                    'Invalid response',
                                                style: TextStyle(
                                                  fontSize: 12 * a11y.textScale,
                                                  color: Colors.red.shade900,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 20,
                                        color: primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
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
