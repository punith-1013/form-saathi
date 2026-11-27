import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/bank_lookup_service.dart';
import '../services/ocr_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import 'bank_branch_picker_dialog.dart';
import 'draft_review_screen.dart';

/// Interactive conversational question-by-question flow screen with TTS/STT, OCR,
/// deterministic validation, and safety guardrails.
class ConversationFlowScreen extends StatefulWidget {
  const ConversationFlowScreen({
    super.key,
    required this.form,
    this.initialAnswers = const {},
    this.initialIndex = 0,
  });

  final FormCatalogueItem form;
  final Map<String, String> initialAnswers;
  final int initialIndex;

  @override
  State<ConversationFlowScreen> createState() => _ConversationFlowScreenState();
}

class _ConversationFlowScreenState extends State<ConversationFlowScreen> {
  late int _currentIndex;
  final Map<String, String> _answers = {};
  final TextEditingController _inputController = TextEditingController();

  final VoiceService _voiceService = VoiceService.instance;
  final ImagePicker _imagePicker = ImagePicker();

  bool _isListening = false;
  bool _isScanning = false;
  String? _currentError;
  bool _showExplanation = false;
  List<BankBranchOption> _karnatakaBranches = [];

  @override
  void initState() {
    super.initState();
    _answers.addAll(widget.initialAnswers);
    _currentIndex = widget.initialIndex.clamp(0, widget.form.fields.length - 1);
    _loadCurrentField();
    _loadBranches();
  }

  Future<void> _loadBranches() async {
    final branches = await BankLookupService.loadKarnatakaBranches();
    if (mounted) {
      setState(() => _karnatakaBranches = branches);
    }
  }

  void _loadCurrentField() {
    final field = widget.form.fields[_currentIndex];
    final existingValue = _answers[field.label] ?? '';
    _inputController.text = existingValue;
    _currentError = null;
    _showExplanation = false;

    // Auto-read question aloud if enabled
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AccessibilityService.instance.autoReadQuestions && mounted) {
        _speakCurrentQuestion();
      }
    });
  }

  @override
  void dispose() {
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    _inputController.dispose();
    super.dispose();
  }

  FormFieldItem get _currentField => widget.form.fields[_currentIndex];

  void _speakCurrentQuestion() {
    final text = '${t(_currentField.label)}. ${t(_currentField.help)}';
    _voiceService.speak(
      text,
      language: appLanguageNotifier.value,
      onMissingVoice: (msg) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t(msg))),
          );
        }
      },
    );
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _voiceService.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final success = await _voiceService.startListening(
      language: appLanguageNotifier.value,
      onListeningState: (listening) {
        if (mounted) setState(() => _isListening = listening);
      },
      onResult: (words) {
        if (mounted) {
          setState(() {
            _inputController.text = words;
            _answers[_currentField.label] = words;
          });
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() => _isListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t('The speech could not be understood. Please try again or type your answer.'),
              ),
            ),
          );
        }
      },
    );

    if (!success && mounted) {
      setState(() => _isListening = false);
    }
  }

  Future<void> _pickImageAndScan(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(source: source);
      if (picked == null) return;
      setState(() => _isScanning = true);

      final bytes = await picked.readAsBytes();
      final extension = picked.name.split('.').last;
      final text = await OcrService.extractTextFromImage(
        bytes,
        extension: extension,
        language: appLanguageNotifier.value == 'kn' ? 'kan+eng' : 'eng+kan',
      );

      _processOcrOutput(text);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('Could not scan the document image.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _pickFileAndScan() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.xFile.readAsBytes();

      setState(() => _isScanning = true);
      String text = '';
      if (file.extension?.toLowerCase() == 'pdf') {
        text = await OcrService.extractTextFromPdf(
          bytes,
          language: appLanguageNotifier.value == 'kn' ? 'kan+eng' : 'eng+kan',
        );
      } else {
        text = await OcrService.extractTextFromImage(
          bytes,
          extension: file.extension ?? 'png',
          language: appLanguageNotifier.value == 'kn' ? 'kan+eng' : 'eng+kan',
        );
      }

      _processOcrOutput(text);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('Could not scan document.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  void _processOcrOutput(String recognizedText) {
    if (recognizedText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('No readable text found on the document.'))),
      );
      return;
    }

    final extracted = OcrService.extractStructuredFields(recognizedText);

    // If current field is recognized, fill it
    for (final entry in extracted.entries) {
      if (entry.key.toLowerCase().contains(_currentField.label.toLowerCase()) ||
          _currentField.label.toLowerCase().contains(entry.key.toLowerCase())) {
        _inputController.text = entry.value;
        _answers[_currentField.label] = entry.value;
        break;
      }
    }

    // Auto-populate other matching fields
    for (final field in widget.form.fields) {
      for (final entry in extracted.entries) {
        if (field.label.toLowerCase().contains(entry.key.toLowerCase()) ||
            entry.key.toLowerCase().contains(field.label.toLowerCase())) {
          _answers[field.label] = entry.value;
        }
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          t('Document scanned! Relevant information has been filled in.'),
        ),
      ),
    );
    setState(() {});
  }

  Future<void> _openBranchPicker() async {
    final selected = await BankBranchPickerDialog.show(
      context,
      branches: _karnatakaBranches,
      initialValue: _inputController.text,
    );

    if (selected != null && mounted) {
      setState(() {
        _inputController.text = selected.formValue;
        _answers[_currentField.label] = selected.formValue;
        _currentError = null;
      });
    }
  }

  Future<void> _validateAndProceed({bool isNext = true}) async {
    // 1. First run deterministic sensitive secrets guardrail
    final secretAlert =
        SensitiveSecretGuard.detectSecretLeak(_inputController.text);
    if (secretAlert != null) {
      _showSecurityWarningDialog(secretAlert);
      return;
    }

    // 2. Validate current field
    final validation = _currentField.validate(
      _inputController.text,
      _answers,
      appLanguageNotifier.value,
    );

    if (!validation.isValid) {
      setState(() => _currentError = validation.errorMessage);
      return;
    }

    // Record answer
    _answers[_currentField.label] = _inputController.text.trim();
    setState(() => _currentError = null);

    if (isNext) {
      if (_currentIndex < widget.form.fields.length - 1) {
        setState(() {
          _currentIndex++;
          _loadCurrentField();
        });
      } else {
        // Form Completed -> Review screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => DraftReviewScreen(
              form: widget.form,
              answers: _answers,
            ),
          ),
        );
      }
    }
  }

  void _showSecurityWarningDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.security_rounded, color: Colors.red, size: 28),
            const SizedBox(width: 8),
            Text(
              t('Security Warning'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          t('FormSaathi never asks for passwords, ATM PINs, CVVs, or OTPs. Please remove this sensitive secret immediately.'),
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(ctx).pop();
              _inputController.clear();
              _answers.remove(_currentField.label);
              setState(() => _currentError = null);
            },
            child: Text(t('Close')),
          ),
        ],
      ),
    );
  }

  Future<void> _saveDraftWithConsent() async {
    final hasConsent = await StorageService.hasSaveConsent();
    if (!hasConsent && mounted) {
      final consentGranted = await _showSaveConsentDialog();
      if (!consentGranted) return;
    }

    // Save draft
    final draft = SavedDraft(
      formTitle: widget.form.title,
      answers: _answers,
      nextQuestionIndex: _currentIndex,
      lastUpdated: DateTime.now(),
      hasSaveConsent: true,
    );

    await StorageService.saveDraft(draft);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('Draft saved to this device. You can resume anytime from My Drafts.'),
          ),
        ),
      );
    }
  }

  Future<bool> _showSaveConsentDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Save Draft Locally?')),
        content: Text(
          t('Your information will only be stored locally on your device so you can continue later. FormSaathi does not transmit your personal data to any external server. Do you consent to saving this draft?'),
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t('Do Not Save')),
          ),
          ElevatedButton(
            onPressed: () async {
              await StorageService.setSaveConsent(true);
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            },
            child: Text(t('Yes, Save Draft')),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
        final isHigh = a11y.isHighContrast;
        final bg = isHigh ? Colors.white : kPaper;
        final cardColor = isHigh ? const Color(0xFFF0F0F0) : Colors.white;
        final textCol = isHigh ? Colors.black : kInk;
        final primary = isHigh ? kHighContrastPrimary : kTeal;

        final totalQuestions = widget.form.fields.length;
        final progress = (_currentIndex + 1) / totalQuestions;
        final isLast = _currentIndex == totalQuestions - 1;

        final isBranchField = _currentField.label == 'Bank and branch' ||
            _currentField.label.toLowerCase().contains('branch');

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: bg,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                if (_currentIndex > 0) {
                  setState(() {
                    _currentIndex--;
                    _loadCurrentField();
                  });
                } else {
                  Navigator.of(context).pop();
                }
              },
              tooltip: t('Previous'),
            ),
            title: Text(
              '${t('Question')} ${_currentIndex + 1} / $totalQuestions',
              style: TextStyle(
                color: textCol,
                fontSize: 16 * a11y.textScale,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              // Save Draft Action
              Semantics(
                button: true,
                label: t('Save draft'),
                child: TextButton.icon(
                  icon: const Icon(Icons.save_outlined, size: 20),
                  label: Text(t('Save draft')),
                  onPressed: _saveDraftWithConsent,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Progress Bar
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: kMint,
                  valueColor: AlwaysStoppedAnimation<Color>(primary),
                  minHeight: 5,
                ),

                // Main question scroll body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Question Title + Speaker button
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                t(_currentField.label),
                                style: TextStyle(
                                  fontSize: 20 * a11y.textScale,
                                  fontWeight: FontWeight.bold,
                                  color: textCol,
                                ),
                              ),
                            ),
                            Semantics(
                              button: true,
                              label: t('Read this option aloud'),
                              child: IconButton(
                                icon: const Icon(Icons.volume_up_rounded),
                                color: primary,
                                tooltip: t('Read this option aloud'),
                                onPressed: _speakCurrentQuestion,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Conversational Explanation: "Why is this asked?"
                        Card(
                          color: cardColor,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(
                                () => _showExplanation = !_showExplanation),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.help_outline_rounded,
                                          color: primary, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          t('Why is this asked?'),
                                          style: TextStyle(
                                            fontSize: 14 * a11y.textScale,
                                            fontWeight: FontWeight.bold,
                                            color: primary,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        _showExplanation
                                            ? Icons.expand_less_rounded
                                            : Icons.expand_more_rounded,
                                        color: primary,
                                      ),
                                    ],
                                  ),
                                  if (_showExplanation) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      t(_currentField.help),
                                      style: TextStyle(
                                        fontSize: 13 * a11y.textScale,
                                        color: textCol,
                                        height: 1.4,
                                      ),
                                    ),
                                    if (_currentField.example.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        '${t('Example:')} ${_currentField.example}',
                                        style: TextStyle(
                                          fontSize: 12 * a11y.textScale,
                                          fontStyle: FontStyle.italic,
                                          color: isHigh ? Colors.black87 : kMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Interactive Input area
                        if (_currentField.options.isNotEmpty) ...[
                          // Dropdown / options choices
                          Text(
                            t('Choose an option:'),
                            style: TextStyle(
                              fontSize: 13 * a11y.textScale,
                              fontWeight: FontWeight.bold,
                              color: textCol,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._currentField.options.map((option) {
                            final isSelected =
                                _inputController.text == option;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: isSelected
                                      ? (isHigh ? Colors.black : kMint)
                                      : Colors.transparent,
                                  foregroundColor: isSelected
                                      ? (isHigh ? Colors.white : primary)
                                      : textCol,
                                  side: BorderSide(
                                    color: isSelected ? primary : Colors.grey.shade400,
                                    width: isSelected ? 2 : 1,
                                  ),
                                  alignment: Alignment.centerLeft,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _inputController.text = option;
                                    _answers[_currentField.label] = option;
                                    _currentError = null;
                                  });
                                },
                                child: Text(
                                  t(option),
                                  style: TextStyle(
                                    fontSize: 14 * a11y.textScale,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ] else if (isBranchField) ...[
                          // Bank Branch Picker Button
                          OutlinedButton.icon(
                            icon: Icon(Icons.account_balance_rounded,
                                color: primary),
                            label: Text(
                              _inputController.text.isEmpty
                                  ? t('Choose from Karnataka Bank Branch list')
                                  : t('Change selected bank branch'),
                              style: TextStyle(fontSize: 14 * a11y.textScale),
                            ),
                            onPressed: _openBranchPicker,
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _inputController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: t(_currentField.hint),
                            ),
                            onChanged: (val) {
                              _answers[_currentField.label] = val;
                              if (_currentError != null) {
                                setState(() => _currentError = null);
                              }
                            },
                          ),
                        ] else ...[
                          // Standard Text Field
                          TextField(
                            controller: _inputController,
                            keyboardType: _currentField.keyboardType,
                            inputFormatters: formattersForField(_currentField),
                            style: TextStyle(
                              fontSize: 16 * a11y.textScale,
                              color: textCol,
                            ),
                            decoration: InputDecoration(
                              hintText: t(_currentField.hint),
                              suffixIcon: _inputController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded),
                                      onPressed: () {
                                        _inputController.clear();
                                        _answers.remove(_currentField.label);
                                        setState(() {});
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: (val) {
                              _answers[_currentField.label] = val;
                              if (_currentError != null) {
                                setState(() => _currentError = null);
                              }
                            },
                          ),
                        ],

                        // Validation Error Display
                        if (_currentError != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded,
                                    color: Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _currentError!,
                                    style: TextStyle(
                                      color: Colors.red.shade900,
                                      fontSize: 13 * a11y.textScale,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),

                        // Input Assists: Voice STT & OCR Scanning
                        Row(
                          children: [
                            // Speech Input Button
                            Expanded(
                              child: Semantics(
                                button: true,
                                label: _isListening
                                    ? t('Stop listening')
                                    : t('Voice input'),
                                child: SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: _isListening
                                          ? Colors.red.shade50
                                          : Colors.transparent,
                                      side: BorderSide(
                                        color: _isListening
                                            ? Colors.red
                                            : (isHigh ? Colors.black : primary),
                                      ),
                                    ),
                                    icon: Icon(
                                      _isListening
                                          ? Icons.mic_rounded
                                          : Icons.mic_none_rounded,
                                      color:
                                          _isListening ? Colors.red : primary,
                                    ),
                                    label: Text(
                                      _isListening
                                          ? t('Listening...')
                                          : t('Voice input'),
                                      style: TextStyle(
                                        fontSize: 13 * a11y.textScale,
                                        color: _isListening
                                            ? Colors.red
                                            : textCol,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onPressed: _toggleVoiceInput,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Document Scan (OCR) Button
                            Expanded(
                              child: Semantics(
                                button: true,
                                label: t('Scan document'),
                                child: SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    icon: _isScanning
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          )
                                        : Icon(Icons.document_scanner_rounded,
                                            color: primary),
                                    label: Text(
                                      _isScanning
                                          ? t('Scanning...')
                                          : t('Scan document'),
                                      style: TextStyle(
                                        fontSize: 13 * a11y.textScale,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onPressed: _isScanning
                                        ? null
                                        : () {
                                            showModalBottomSheet(
                                              context: context,
                                              builder: (ctx) => SafeArea(
                                                child: Wrap(
                                                  children: [
                                                    ListTile(
                                                      leading: const Icon(
                                                          Icons.camera_alt_rounded),
                                                      title: Text(t(
                                                          'Take a photo of document')),
                                                      onTap: () {
                                                        Navigator.of(ctx).pop();
                                                        _pickImageAndScan(
                                                            ImageSource.camera);
                                                      },
                                                    ),
                                                    ListTile(
                                                      leading: const Icon(
                                                          Icons.photo_library_rounded),
                                                      title: Text(t(
                                                          'Choose photo from gallery')),
                                                      onTap: () {
                                                        Navigator.of(ctx).pop();
                                                        _pickImageAndScan(
                                                            ImageSource.gallery);
                                                      },
                                                    ),
                                                    ListTile(
                                                      leading: const Icon(
                                                          Icons.picture_as_pdf_rounded),
                                                      title: Text(t(
                                                          'Choose PDF / document file')),
                                                      onTap: () {
                                                        Navigator.of(ctx).pop();
                                                        _pickFileAndScan();
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Action Navigation Bar (Previous & Next/Review)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    border: Border(
                      top: BorderSide(
                        color: isHigh ? Colors.black : Colors.grey.shade300,
                        width: isHigh ? 1.5 : 0.8,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Previous button
                      if (_currentIndex > 0) ...[
                        Expanded(
                          flex: 1,
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _currentIndex--;
                                  _loadCurrentField();
                                });
                              },
                              child: Text(
                                t('Previous'),
                                style: TextStyle(fontSize: 14 * a11y.textScale),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],

                      // Next or Finish & Review Button
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => _validateAndProceed(isNext: true),
                            child: Text(
                              isLast
                                  ? t('Finish & Review')
                                  : t('Next question'),
                              style: TextStyle(
                                fontSize: 15 * a11y.textScale,
                                fontWeight: FontWeight.bold,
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
      },
    );
  }
}
