import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../models/bank_form_template.dart';
import '../services/accessibility_service.dart';
import '../services/bank_lookup_service.dart';
import '../services/bank_template_questions.dart';
import '../services/ocr_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../src/document_scanner_stub.dart'
    if (dart.library.io) '../src/document_scanner_io.dart'
    as document_scanner;
import 'bank_branch_picker_dialog.dart';
import 'draft_review_screen.dart';
import 'guided_form_scan_screen.dart';
import 'guided_service_draft_screen.dart';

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
  static const String _bankFormLabelsKey = '__formsaathi_bank_form_labels';
  static const String _legacyBankFormChoiceLabel =
      'Does the bank require a form for this request?';
  static const String _legacyScanBankFormOption = 'Yes — scan the bank form';
  static const String _bankAndBranchLabel = 'Bank and branch';

  late int _currentIndex;
  late List<FormFieldItem> _flowFields;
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
    _flowFields = _buildFlowFields(_savedBankFormLabels());
    final removedLegacyQuestion =
        !widget.form.isPublicService &&
        widget.initialAnswers.containsKey(_legacyBankFormChoiceLabel);
    final restoredIndex = widget.initialIndex - (removedLegacyQuestion ? 1 : 0);
    _currentIndex = restoredIndex.clamp(0, _flowFields.length - 1);
    _loadCurrentField();
    _loadBranches();
  }

  List<String> _savedBankFormLabels() {
    if (widget.form.isPublicService) return const [];
    try {
      final decoded = jsonDecode(_answers[_bankFormLabelsKey] ?? '[]');
      if (decoded is List) {
        return decoded.map((value) => value.toString()).toList();
      }
    } catch (_) {
      // Old or damaged drafts simply resume without scanned extra fields.
    }
    return const [];
  }

  List<FormFieldItem> _buildFlowFields(List<String> legacyScannedLabels) {
    final fields = List<FormFieldItem>.of(widget.form.fields);
    if (widget.form.isPublicService) return fields;

    var branchIndex = fields.indexWhere(
      (field) => field.label.toLowerCase() == _bankAndBranchLabel.toLowerCase(),
    );
    if (branchIndex < 0) {
      fields.insert(
        0,
        const FormFieldItem(
          label: _bankAndBranchLabel,
          help: 'Choose the bank and branch where you will complete this request.',
          hint: 'Search for a bank and branch',
          validationRules: [
            FormValidationRule(type: FormValidationType.required),
          ],
        ),
      );
      branchIndex = 0;
    }

    final fieldsWithoutLegacyChoice = fields
        .where((field) => field.label != _legacyBankFormChoiceLabel)
        .toList();
    if (widget.form.id == 'open_fixed_deposit' &&
        RegExp(
          r'^Bank:\s*IDFC FIRST Bank\s*$',
          multiLine: true,
          caseSensitive: false,
        ).hasMatch(_answers[_bankAndBranchLabel] ?? '')) {
      final index = fieldsWithoutLegacyChoice.indexWhere(
        (field) => field.label == _bankAndBranchLabel,
      );
      fieldsWithoutLegacyChoice.insert(
        index + 1,
        const FormFieldItem(
          label: 'IDFC deposit customer type',
          help: 'The bank uses different forms for existing and new customers. New customers can view the original in Published bank forms.',
          hint: 'Customer type',
          options: ['Existing customer', 'New to bank'],
        ),
      );
    }
    final dynamicFields = legacyScannedLabels
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .where(
          (label) =>
              label.toLowerCase() != _bankAndBranchLabel.toLowerCase() &&
              label.toLowerCase() != _legacyBankFormChoiceLabel.toLowerCase(),
        )
        .toSet()
        .map(
          (label) => FormFieldItem(
            label: label,
            help: 'This question was read from your bank form. Check the printed form and ask bank staff if the wording is unclear.',
            hint: 'Enter the answer requested by the bank form',
            validationRules: const [],
          ),
        )
        .toList();

    // Keep old drafts that were built from a scanned bank form resumable,
    // without showing the removed form-choice step to new users.
    if (widget.initialAnswers[_legacyBankFormChoiceLabel] ==
            _legacyScanBankFormOption &&
        dynamicFields.isNotEmpty) {
      final branch = fieldsWithoutLegacyChoice.firstWhere(
        (field) =>
            field.label.toLowerCase() == _bankAndBranchLabel.toLowerCase(),
      );
      return [branch, ...dynamicFields];
    }

    final template = BankFormTemplates.resolve(widget.form, _answers);
    if (template != null) {
      if (template.formId == 'nach_mandate') {
        final frequency = fieldsWithoutLegacyChoice.indexWhere(
          (f) => f.label == 'Debit frequency',
        );
        if (frequency >= 0) {
          fieldsWithoutLegacyChoice[frequency] = const FormFieldItem(
            label: 'Debit frequency',
            help: 'Choose the frequency requested by the payee.',
            hint: 'Debit frequency',
            options: [
              'Daily',
              'Weekly',
              'Bi-monthly',
              'Monthly',
              'Quarterly',
              'Half-yearly',
              'Annually',
              'As and when presented',
            ],
          );
        }
      }
      if (template.bank == 'IDFC FIRST Bank') {
        if (template.formId == 'open_fixed_deposit') {
          fieldsWithoutLegacyChoice.removeWhere(
            (field) => field.label == 'Tenure (months or years)',
          );
        }
        if (template.formId == 'close_fixed_deposit') {
          fieldsWithoutLegacyChoice.removeWhere(
            (field) => field.label == 'Reason for closure',
          );
        }
        for (var i = 0; i < fieldsWithoutLegacyChoice.length; i++) {
          final label = fieldsWithoutLegacyChoice[i].label;
          if (template.formId == 'close_bank_account' &&
              label == 'Balance settlement mode') {
            fieldsWithoutLegacyChoice[i] = const FormFieldItem(
              label: 'Balance settlement mode',
              help: 'Choose how to receive the remaining balance.',
              hint: 'Settlement mode',
              options: [
                'Transfer to another bank',
                'Transfer to IDFC FIRST Bank',
                'Demand draft',
                'Cash',
              ],
            );
          }
          if (template.formId == 'standing_instruction' &&
              label == 'Frequency') {
            fieldsWithoutLegacyChoice[i] = const FormFieldItem(
              label: 'Frequency',
              help: 'Choose how often the transfer should occur.',
              hint: 'Frequency',
              options: [
                'Weekly',
                'Fortnightly',
                'Monthly',
                'Quarterly',
                'Half Yearly',
                'Yearly',
              ],
            );
          }
        }
      }
      if (template.bank == 'Axis Bank' &&
          template.formId == 'close_bank_account') {
        for (var i = 0; i < fieldsWithoutLegacyChoice.length; i++) {
          final label = fieldsWithoutLegacyChoice[i].label;
          if (label == 'Reason for closure') {
            fieldsWithoutLegacyChoice[i] = const FormFieldItem(
              label: 'Reason for closure',
              help: 'Choose the reason shown on the Axis closure form.',
              hint: 'Reason for closure',
              options: BankFormTemplates.axisClosureReasons,
            );
          } else if (label == 'Balance settlement mode') {
            fieldsWithoutLegacyChoice[i] = const FormFieldItem(
              label: 'Balance settlement mode',
              help: 'Choose how to receive the remaining balance.',
              hint: 'Settlement mode',
              options: [
                'Transfer to another bank',
                'Transfer to Axis Bank',
                'Demand draft',
              ],
            );
          }
        }
      }
      if (template.formId == 'bank_savings_account') {
        fieldsWithoutLegacyChoice.removeWhere(
          (field) =>
              field.label == 'Account type requested' ||
              field.label == 'Aadhaar number' ||
              (field.label == 'Nominee full name' &&
                  !template.slots.any((slot) => slot.key == 'nominee')),
        );
      }
      if (template.formId == 'neft_rtgs_transfer') {
        fieldsWithoutLegacyChoice.removeWhere(
          (field) => field.label == 'Beneficiary bank and branch',
        );
      }
      final existing = fieldsWithoutLegacyChoice
          .map((field) => field.label)
          .toSet();
      fieldsWithoutLegacyChoice.addAll(
        bankTemplateQuestions(
          template,
          _answers,
        ).where((field) => !existing.contains(field.label)),
      );
    }
    return fieldsWithoutLegacyChoice;
  }

  Future<void> _loadBranches() async {
    final branches = await BankLookupService.loadKarnatakaBranches();
    if (mounted) {
      setState(() => _karnatakaBranches = branches);
    }
  }

  void _loadCurrentField() {
    final field = _flowFields[_currentIndex];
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

  FormFieldItem get _currentField => _flowFields[_currentIndex];

  void _speakCurrentQuestion() {
    final text = '${t(_currentField.label)}. ${t(_currentField.help)}';
    _voiceService.speak(
      text,
      language: appLanguageNotifier.value,
      onMissingVoice: (msg) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(t(msg))));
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
                t(
                  'The speech could not be understood. Please try again or type your answer.',
                ),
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
      setState(() => _isScanning = true);

      if (source == ImageSource.camera) {
        List<Uint8List>? scannedPages;
        try {
          scannedPages = await document_scanner.scanDocumentImages();
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  t(
                    'The enhanced scanner is unavailable right now. Opening the regular camera instead.',
                  ),
                ),
              ),
            );
          }
        }
        if (scannedPages != null) {
          if (scannedPages.isEmpty) return;
          final pageTexts = <String>[];
          for (final page in scannedPages) {
            final pageText = await OcrService.extractTextFromImage(
              page,
              extension: 'jpg',
              language: appLanguageNotifier.value == 'kn'
                  ? 'kan+eng'
                  : 'eng+kan',
            );
            if (pageText.trim().isNotEmpty) pageTexts.add(pageText.trim());
          }
          await _processOcrOutput(pageTexts.join('\n\n'));
          return;
        }
      }

      final picked = await _imagePicker.pickImage(source: source);
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final extension = picked.name.split('.').last;
      final text = await OcrService.extractTextFromImage(
        bytes,
        extension: extension,
        language: appLanguageNotifier.value == 'kn' ? 'kan+eng' : 'eng+kan',
      );

      await _processOcrOutput(text);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${t('Could not scan the document image.')} $error'),
            duration: const Duration(seconds: 8),
          ),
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

      await _processOcrOutput(text);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${t('Could not scan document.')} $error'),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _processOcrOutput(String recognizedText) async {
    if (recognizedText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('No readable text found on the document.'))),
      );
      return;
    }

    final extracted = OcrService.extractStructuredFields(recognizedText);
    final matched = OcrService.matchExtractedFields(_flowFields, extracted);

    if (matched.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            extracted.isEmpty
                ? t(
                    'The photo was readable, but no supported details were recognized. Try a clearer, closer photo or enter the answer manually.',
                  )
                : t(
                    'Text was recognized, but it did not match a question in this form. Please enter the answer manually.',
                  ),
          ),
          duration: const Duration(seconds: 6),
        ),
      );
      return;
    }

    await _reviewScannedAnswers(matched);
  }

  Future<void> _reviewScannedAnswers(Map<String, String> matched) async {
    final selected = Set<String>.of(matched.keys);
    final controllers = <String, TextEditingController>{
      for (final entry in matched.entries)
        entry.key: TextEditingController(text: entry.value),
    };

    try {
      final confirmed = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(t('Review scanned answers')),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(
                        'Check and edit the values found in your scan before filling them into the form.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...matched.keys.map((label) {
                      final isChecked = selected.contains(label);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: isChecked,
                              title: Text(
                                t(label),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onChanged: (checked) => setDialogState(() {
                                if (checked == true) {
                                  selected.add(label);
                                } else {
                                  selected.remove(label);
                                }
                              }),
                            ),
                            TextField(
                              controller: controllers[label],
                              enabled: isChecked,
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                isDense: true,
                                labelText: t(label),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(t('Cancel')),
              ),
              ElevatedButton(
                onPressed: () {
                  final result = <String, String>{};
                  for (final label in selected) {
                    final value = controllers[label]?.text.trim() ?? '';
                    if (value.isNotEmpty) {
                      result[label] = value;
                    }
                  }
                  Navigator.pop(dialogContext, result);
                },
                child: Text(t('Apply selected answers')),
              ),
            ],
          ),
        ),
      );

      if (!mounted || confirmed == null) return;
      if (confirmed.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('No scanned answers were applied.'))),
        );
        return;
      }

      setState(() {
        for (final entry in confirmed.entries) {
          _answers[entry.key] = entry.value;
        }
        if (confirmed.containsKey(_currentField.label)) {
          _inputController.text = _answers[_currentField.label] ?? '';
          _currentError = null;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${t('Applied scanned answers to the form.')} (${confirmed.length})',
          ),
        ),
      );
    } finally {
      for (final controller in controllers.values) {
        controller.dispose();
      }
    }
  }

  Widget _selectedBankBranchCard(bool isHigh) {
    final lines = _inputController.text.split('\n');
    String detail(String label) {
      for (final line in lines) {
        if (line.toLowerCase().startsWith('${label.toLowerCase()}:')) {
          return line.substring(line.indexOf(':') + 1).trim();
        }
      }
      return '';
    }

    final bank = detail('Bank');
    final branch = detail('Branch');
    final city = detail('City');
    final district = detail('District');
    final ifsc = detail('IFSC');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHigh ? Colors.white : kMint,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isHigh ? Colors.black : const Color(0xFFC9E3DA),
          width: isHigh ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: isHigh ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.account_balance_rounded,
              color: isHigh ? Colors.white : kTeal,
              size: 22,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bank,
                  style: const TextStyle(
                    color: kInk,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(branch, style: const TextStyle(color: kInk, fontSize: 13)),
                const SizedBox(height: 3),
                Text(
                  '$city${district.isEmpty ? '' : ', $district'}',
                  style: const TextStyle(color: kMuted, fontSize: 12),
                ),
                if (ifsc.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    'IFSC: $ifsc',
                    style: const TextStyle(
                      color: kMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: kTeal, size: 20),
        ],
      ),
    );
  }

  Future<void> _openBranchPicker() async {
    if (_karnatakaBranches.isEmpty) {
      final branches = await BankLookupService.loadKarnatakaBranches();
      if (!mounted) return;
      setState(() => _karnatakaBranches = branches);
    }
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
    final secretAlert = SensitiveSecretGuard.detectSecretLeak(
      _inputController.text,
    );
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
    final answeredLabel = _currentField.label;
    _answers[answeredLabel] = _inputController.text.trim();
    if (isNext &&
        !widget.form.isPublicService &&
        answeredLabel == _bankAndBranchLabel) {
      final template = BankFormTemplates.resolve(widget.form, _answers);
      if (template != null) {
        final rawBankBranch = _answers[_bankAndBranchLabel] ?? '';
        final branch =
            RegExp(r'^Branch:\s*(.+)$', multiLine: true, caseSensitive: false)
                .firstMatch(rawBankBranch)
                ?.group(1)
                ?.trim() ??
            '';
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => GuidedFormScanScreen(
              initialBankTemplate: template,
              selectedServiceTitle: widget.form.title,
              initialBankAnswers: {
                if (branch.isNotEmpty) 'branch': branch,
                if (rawBankBranch.trim().isNotEmpty)
                  'Bank and branch': rawBankBranch.trim(),
              },
            ),
          ),
        );
        return;
      }
      final branch = _answers[_bankAndBranchLabel] ?? '';
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              GuidedServiceDraftScreen(form: widget.form, branch: branch),
        ),
      );
      return;
    }
    setState(() {
      _currentError = null;
      if ((answeredLabel == _bankAndBranchLabel ||
              answeredLabel == 'Balance settlement mode' ||
              answeredLabel == 'Deposit amount (INR)' ||
              answeredLabel == 'Proceeds destination' ||
              answeredLabel == 'IDFC deposit customer type' ||
              answeredLabel == 'Nomination action' ||
              answeredLabel == 'Nominee age') &&
          !widget.form.isPublicService) {
        _flowFields = _buildFlowFields(_savedBankFormLabels());
      }
    });

    if (isNext) {
      if (_currentIndex < _flowFields.length - 1) {
        setState(() {
          _currentIndex++;
          _loadCurrentField();
        });
      } else {
        // Form Completed -> Review screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => DraftReviewScreen(
              form: widget.form.copyWith(fields: _flowFields),
              answers: Map<String, String>.of(_answers),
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
          t(
            'FormSaathi never asks for passwords, ATM PINs, CVVs, or OTPs. Please remove this sensitive secret immediately.',
          ),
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
            t(
              'Draft saved to this device. You can resume anytime from My Drafts.',
            ),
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
          t(
            'Your information will only be stored locally on your device so you can continue later. FormSaathi does not transmit your personal data to any external server. Do you consent to saving this draft?',
          ),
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

        final totalQuestions = _flowFields.length;
        final progress = (_currentIndex + 1) / totalQuestions;
        final isLast = _currentIndex == totalQuestions - 1;

        final isBranchField =
            _currentField.label == 'Bank and branch' ||
            _currentField.label.toLowerCase() ==
                _bankAndBranchLabel.toLowerCase();
        final hasSelectedBankBranch = _inputController.text.contains('\nIFSC:');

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
                      horizontal: 20,
                      vertical: 16,
                    ),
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
                              () => _showExplanation = !_showExplanation,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.help_outline_rounded,
                                        color: primary,
                                        size: 20,
                                      ),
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
                                          color: isHigh
                                              ? Colors.black87
                                              : kMuted,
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
                            final isSelected = _inputController.text == option;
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
                                    color: isSelected
                                        ? primary
                                        : Colors.grey.shade400,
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
                          if (hasSelectedBankBranch) ...[
                            _selectedBankBranchCard(isHigh),
                            const SizedBox(height: 8),
                          ] else ...[
                            TextField(
                              controller: _inputController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                hintText: t(_currentField.hint),
                                prefixIcon: const Icon(
                                  Icons.edit_location_alt_outlined,
                                ),
                              ),
                              onChanged: (val) {
                                _answers[_currentField.label] = val;
                                if (_currentError != null) {
                                  setState(() => _currentError = null);
                                }
                              },
                            ),
                            const SizedBox(height: 8),
                          ],
                          OutlinedButton.icon(
                            icon: Icon(
                              Icons.account_balance_rounded,
                              color: primary,
                            ),
                            label: Text(
                              hasSelectedBankBranch
                                  ? t('Change bank or branch')
                                  : t('Search and select bank branch'),
                              style: TextStyle(fontSize: 14 * a11y.textScale),
                            ),
                            onPressed: _openBranchPicker,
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
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: Colors.red,
                                  size: 20,
                                ),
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
                                      color: _isListening
                                          ? Colors.red
                                          : primary,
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
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Icon(
                                            Icons.document_scanner_rounded,
                                            color: primary,
                                          ),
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
                                                        Icons
                                                            .camera_alt_rounded,
                                                      ),
                                                      title: Text(
                                                        t(
                                                          'Take a photo of document',
                                                        ),
                                                      ),
                                                      onTap: () {
                                                        Navigator.of(ctx).pop();
                                                        _pickImageAndScan(
                                                          ImageSource.camera,
                                                        );
                                                      },
                                                    ),
                                                    ListTile(
                                                      leading: const Icon(
                                                        Icons
                                                            .photo_library_rounded,
                                                      ),
                                                      title: Text(
                                                        t(
                                                          'Choose photo from gallery',
                                                        ),
                                                      ),
                                                      onTap: () {
                                                        Navigator.of(ctx).pop();
                                                        _pickImageAndScan(
                                                          ImageSource.gallery,
                                                        );
                                                      },
                                                    ),
                                                    ListTile(
                                                      leading: const Icon(
                                                        Icons
                                                            .picture_as_pdf_rounded,
                                                      ),
                                                      title: Text(
                                                        t(
                                                          'Choose PDF / document file',
                                                        ),
                                                      ),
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
