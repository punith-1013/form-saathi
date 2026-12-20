import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/voice_service.dart';
import 'conversation_flow_screen.dart';
import 'published_bank_form_list.dart';

/// Form overview screen presenting official metadata, disclaimers, document requirements, and start action.
class FormOverviewScreen extends StatelessWidget {
  const FormOverviewScreen({super.key, required this.form, this.existingDraft});

  final FormCatalogueItem form;
  final SavedDraft? existingDraft;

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
              t(form.title),
              style: TextStyle(
                color: textCol,
                fontSize: 18 * a11y.textScale,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.volume_up_rounded),
                color: primary,
                tooltip: t('Read this option aloud'),
                onPressed: () {
                  final textToSpeak =
                      '${t(form.title)}. ${t(form.summary)}. ${t('Official Source:')} ${form.officialSourceUrl}';
                  VoiceService.instance.speak(
                    textToSpeak,
                    language: appLanguageNotifier.value,
                    onMissingVoice: (message) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(t(message))));
                    },
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Prominent Trust & Safety Banner
                Container(
                  padding: const EdgeInsets.all(14),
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
                const SizedBox(height: 16),

                // Banking services use an in-app sample form selected by service.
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
                              form.category == 'Banking'
                                  ? Icons.assignment_rounded
                                  : Icons.verified_user_rounded,
                              color: primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t(
                                form.category == 'Banking'
                                    ? 'Bank form preparation'
                                    : 'Official Source:',
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13 * a11y.textScale,
                                color: textCol,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (form.category == 'Banking')
                          Text(
                            t(
                              'For bank and service combinations with a mapped official layout, FormSaathi fills selected fields on the bank’s form. Other services use a FormSaathi draft; the published PDFs below are reference copies to view.',
                            ),
                            style: TextStyle(
                              fontSize: 12 * a11y.textScale,
                              color: isHigh ? Colors.black87 : kMuted,
                            ),
                          )
                        else if (form.officialSourceUrl.isNotEmpty)
                          SelectableText(
                            form.officialSourceUrl,
                            style: TextStyle(
                              fontSize: 12 * a11y.textScale,
                              color: primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        if (form.category != 'Banking') ...[
                          const SizedBox(height: 8),
                          Text(
                            '${t('Last checked:')} ${form.lastCheckedDate}',
                            style: TextStyle(
                              fontSize: 12 * a11y.textScale,
                              color: isHigh ? Colors.black87 : kMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (form.category == 'Banking')
                  PublishedBankFormList(serviceId: form.id),

                // Summary & Category
                Card(
                  color: cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: kMint,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                t(form.category),
                                style: TextStyle(
                                  color: primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12 * a11y.textScale,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t(form.summary),
                          style: TextStyle(
                            fontSize: 15 * a11y.textScale,
                            color: textCol,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Documents Checklist Section
                Text(
                  t('Bring these documents'),
                  style: TextStyle(
                    fontSize: 17 * a11y.textScale,
                    fontWeight: FontWeight.bold,
                    color: textCol,
                  ),
                ),
                const SizedBox(height: 10),
                ...form.documents.map(
                  (doc) => Card(
                    color: cardColor,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t(doc.name),
                            style: TextStyle(
                              fontSize: 15 * a11y.textScale,
                              fontWeight: FontWeight.bold,
                              color: textCol,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '• ${t('ORIGINAL')}: ${t(doc.original)}',
                            style: TextStyle(
                              fontSize: 13 * a11y.textScale,
                              color: textCol,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '• ${t('PHOTOCOPY')}: ${t(doc.copy)}',
                            style: TextStyle(
                              fontSize: 13 * a11y.textScale,
                              color: textCol,
                            ),
                          ),
                          if (doc.note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              t(doc.note),
                              style: TextStyle(
                                fontSize: 12 * a11y.textScale,
                                fontStyle: FontStyle.italic,
                                color: isHigh ? Colors.black54 : kMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Questions count info
                Text(
                  '${form.fields.length} ${t('Questions to prepare this form')}',
                  style: TextStyle(
                    fontSize: 13 * a11y.textScale,
                    color: isHigh ? Colors.black87 : kMuted,
                  ),
                ),
                const SizedBox(height: 24),

                // Primary Start / Resume Button
                Semantics(
                  button: true,
                  label: existingDraft != null
                      ? t('Resume draft')
                      : t('Start answering questions'),
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ConversationFlowScreen(
                              form: form,
                              initialAnswers: existingDraft?.answers ?? {},
                              initialIndex:
                                  existingDraft?.nextQuestionIndex ?? 0,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        existingDraft != null
                            ? t('Resume draft')
                            : t('Start answering questions'),
                        style: TextStyle(
                          fontSize: 16 * a11y.textScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
