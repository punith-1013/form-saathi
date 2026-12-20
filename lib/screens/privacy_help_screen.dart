import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/storage_service.dart';
import 'accessibility_dialog.dart';

/// Privacy and Help screen enforcing user data sovereignty, draft deletion,
/// and accessibility support.
class PrivacyHelpScreen extends StatefulWidget {
  const PrivacyHelpScreen({
    super.key,
    this.currentDraftTitle,
    this.onDraftsChanged,
  });

  final String? currentDraftTitle;
  final VoidCallback? onDraftsChanged;

  @override
  State<PrivacyHelpScreen> createState() => _PrivacyHelpScreenState();
}

class _PrivacyHelpScreenState extends State<PrivacyHelpScreen> {
  List<SavedDraft> _allDrafts = [];

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    final drafts = await StorageService.loadDrafts(formCatalogueList);
    if (mounted) {
      setState(() => _allDrafts = drafts);
    }
  }

  Future<void> _deleteDraft(String title) async {
    await StorageService.deleteDraft(title);
    await _loadDrafts();
    if (widget.onDraftsChanged != null) widget.onDraftsChanged!();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t('Draft deleted.'))));
    }
  }

  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Delete All My Data')),
        content: Text(
          t(
            'Are you sure you want to delete all saved drafts and reset your settings? This action cannot be undone.',
          ),
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t('Delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await StorageService.clearAllUserData();
      await _loadDrafts();
      if (widget.onDraftsChanged != null) widget.onDraftsChanged!();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('All data has been deleted.'))),
        );
      }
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
        final isKn = appLanguageNotifier.value == 'kn';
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
            title: Text(
              t('Privacy & Help'),
              style: TextStyle(
                color: textCol,
                fontSize: 18 * a11y.textScale,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Privacy Trust Card
                Card(
                  color: cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.shield_outlined,
                              color: kTeal,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              t('Your privacy comes first'),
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
                          isKn
                              ? 'FormSaathi ಒಂದು ಸ್ವತಂತ್ರ ಯೋಜನೆಯಾಗಿದೆ — ಇದು ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ಅಥವಾ ಸರ್ಕಾರಿ ಆ್ಯಪ್ ಅಲ್ಲ. ಎಲ್ಲಾ ಡ್ರಾಫ್ಟ್ ಮತ್ತು OCR ಸ್ಕ್ಯಾನ್‌ಗಳು ನಿಮ್ಮ ಸಾಧನದಲ್ಲೇ ಉಳಿಯುತ್ತವೆ.'
                              : 'FormSaathi is an independent project — it is not an official bank or government app. All drafts and OCR scans stay on your device.',
                          style: TextStyle(
                            fontSize: 13 * a11y.textScale,
                            fontWeight: FontWeight.w600,
                            color: textCol,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t(
                            'Draft answers are saved only on this device. FormSaathi does not send your draft answers to any external server or company.',
                          ),
                          style: TextStyle(
                            fontSize: 13 * a11y.textScale,
                            color: textCol,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t(
                            'You can clear your local draft anytime from this screen or when reviewing your answers.',
                          ),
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

                // Data Sovereignty / Deletion Controls
                Text(
                  t('Data management'),
                  style: TextStyle(
                    fontSize: 16 * a11y.textScale,
                    fontWeight: FontWeight.bold,
                    color: textCol,
                  ),
                ),
                const SizedBox(height: 8),

                // Delete Drafts List
                if (_allDrafts.isNotEmpty) ...[
                  ..._allDrafts.map((d) {
                    return Card(
                      color: cardColor,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(
                          Icons.description_outlined,
                          color: kTeal,
                        ),
                        title: Text(
                          t(d.formTitle),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14 * a11y.textScale,
                            color: textCol,
                          ),
                        ),
                        subtitle: Text(
                          '${d.answers.length} ${t('answers entered')}',
                          style: TextStyle(fontSize: 12 * a11y.textScale),
                        ),
                        trailing: Semantics(
                          button: true,
                          label: '${t('Delete Draft')} ${d.formTitle}',
                          child: IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.red,
                            ),
                            tooltip: t('Delete Draft'),
                            onPressed: () => _deleteDraft(d.formTitle),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                ],

                // Delete All Data Button
                Semantics(
                  button: true,
                  label: t('Delete All My Data'),
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red, width: 1.5),
                      ),
                      icon: const Icon(Icons.delete_forever_rounded),
                      label: Text(
                        t('Delete All My Data'),
                        style: TextStyle(
                          fontSize: 14 * a11y.textScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _deleteAllData,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Accessibility Settings Shortcut
                Card(
                  color: cardColor,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Icon(
                      Icons.accessibility_new_rounded,
                      color: primary,
                      size: 28,
                    ),
                    title: Text(
                      t('Accessibility Settings'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15 * a11y.textScale,
                        color: textCol,
                      ),
                    ),
                    subtitle: Text(
                      t('Adjust text size, contrast, and voice assistance'),
                      style: TextStyle(
                        fontSize: 12 * a11y.textScale,
                        color: isHigh ? Colors.black87 : kMuted,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => AccessibilitySettingsDialog.show(context),
                  ),
                ),
                const SizedBox(height: 20),

                // FAQs and Guide
                Text(
                  t('Frequently Asked Questions'),
                  style: TextStyle(
                    fontSize: 16 * a11y.textScale,
                    fontWeight: FontWeight.bold,
                    color: textCol,
                  ),
                ),
                const SizedBox(height: 8),
                _buildFaqItem(
                  question: 'Does FormSaathi submit forms automatically?',
                  answer: 'No. FormSaathi prepares a draft and can open an official portal, but it does not submit forms or verify your identity. Submit through the bank or government portal/office. Never enter an OTP, PIN, CVV, or password in FormSaathi.',
                  a11y: a11y,
                  cardColor: cardColor,
                  textCol: textCol,
                ),
                _buildFaqItem(
                  question: 'How do I scan my Aadhaar or PAN card?',
                  answer: 'Tap "Scan document" while answering a question. On Android, the document scanner detects page edges and straightens/crops the page; it may need internet the first time to download the scanner from Google Play services. If it is unavailable, FormSaathi opens the regular camera. OCR runs on the device. You can also choose a photo or PDF. FormSaathi only fills values it recognizes; check each value. If a bank form label is missed, add it manually. Do not scan or enter PINs, passwords, CVV, or OTPs.',
                  a11y: a11y,
                  cardColor: cardColor,
                  textCol: textCol,
                ),
                _buildFaqItem(
                  question:
                      'Can I use FormSaathi without an internet connection?',
                  answer: 'The installed Android app can use its bundled OCR language files and save drafts and visit plans on this device. Opening official portals needs internet. The browser version may need internet to load its OCR engine. Sample appointment slots are not live availability.',
                  a11y: a11y,
                  cardColor: cardColor,
                  textCol: textCol,
                ),
                _buildFaqItem(
                  question: 'Is my visit token accepted by the bank or office?',
                  answer: 'FormSaathi queue numbers are issued when participating staff accept a request and manage it in the shared appointment service. They are not connected to an institution’s separate appointment or queue system unless that institution separately integrates and authorizes it.',
                  a11y: a11y,
                  cardColor: cardColor,
                  textCol: textCol,
                ),
                _buildFaqItem(
                  question:
                      'Will new features appear without updating the app?',
                  answer: 'New slots and service information can update from a shared online service once one is connected. New app features and code still need an app update through Google Play or the App Store. This project does not have a bank/government server or store release connection yet.',
                  a11y: a11y,
                  cardColor: cardColor,
                  textCol: textCol,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFaqItem({
    required String question,
    required String answer,
    required AccessibilityService a11y,
    required Color cardColor,
    required Color textCol,
  }) {
    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          t(question),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14 * a11y.textScale,
            color: textCol,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Text(
              t(answer),
              style: TextStyle(
                fontSize: 13 * a11y.textScale,
                color: textCol,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
