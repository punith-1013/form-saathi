import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../data/form_catalogue_data.dart';
import '../data/guided_form_strings.dart';
import '../data/guided_form_templates.dart';
import '../models/form_catalogue_model.dart';
import '../models/guided_form_template.dart';
import '../services/form_matcher.dart';
import '../services/ocr_service.dart';
import '../services/pdf_export_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../src/document_scanner_stub.dart'
    if (dart.library.io) '../src/document_scanner_io.dart'
    as document_scanner;
import '../widgets/form_overlay_painter.dart';

/// Interactive "Guided Form Scanner & Step-by-Step CG Overlay" screen.
class GuidedFormScanScreen extends StatefulWidget {
  const GuidedFormScanScreen({
    super.key,
    this.initialImageBytes,
    this.initialTemplateId,
    this.initialOcrText,
  });

  final Uint8List? initialImageBytes;
  final String? initialTemplateId;
  final String? initialOcrText;

  @override
  State<GuidedFormScanScreen> createState() => _GuidedFormScanScreenState();
}

class _GuidedFormScanScreenState extends State<GuidedFormScanScreen>
    with SingleTickerProviderStateMixin {
  static const Color _brandBlue = Color(0xFF1B5E83);
  static const Color _viewportBg = Color(0xFF2D343C);
  static const Color _progressTrack = Color(0xFFD9E6EE);
  static const Color _cyanTint = Color(0xFFE0F7FA);

  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _inputController = TextEditingController();
  final TransformationController _transformController =
      TransformationController();

  late final AnimationController _boxAnimController;
  Animation<Rect?>? _boxRectAnimation;

  Uint8List? _imageBytes;
  Size _imageSize = Size.zero;
  Size _lastViewportSize = Size.zero;

  FormTemplate? _activeTemplate;
  bool _isAutoDetected = false;
  int _currentStepIndex = 0;
  final Map<String, String> _answers = {};

  bool _isScanning = false;
  bool _isListening = false;
  bool _isExporting = false;
  double _currentScale = 1.0;

  @override
  void initState() {
    super.initState();
    _boxAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addListener(() {
        if (mounted) setState(() {});
      });

    _transformController.addListener(() {
      final scale = _transformController.value.getMaxScaleOnAxis();
      if ((scale - _currentScale).abs() > 0.02 && mounted) {
        setState(() => _currentScale = scale);
      }
    });

    if (widget.initialTemplateId != null) {
      final match = guidedFormTemplates.where(
        (t) => t.id == widget.initialTemplateId,
      );
      if (match.isNotEmpty) {
        _activeTemplate = match.first;
      }
    }

    if (widget.initialImageBytes != null) {
      _loadImageBytes(
        widget.initialImageBytes!,
        ocrTextOverride: widget.initialOcrText,
      );
    }
  }

  @override
  void dispose() {
    _boxAnimController.dispose();
    _inputController.dispose();
    _transformController.dispose();
    VoiceService.instance.stopSpeaking();
    VoiceService.instance.stopListening();
    super.dispose();
  }

  String get _lang => appLanguageNotifier.value == 'kn' ? 'kn' : 'en';

  String _tr(String key) => GuidedFormStrings.get(key, _lang);

  FormSectionStep? get _currentStep {
    final template = _activeTemplate;
    if (template == null || template.steps.isEmpty) return null;
    final idx = _currentStepIndex.clamp(0, template.steps.length - 1);
    return template.steps[idx];
  }

  Rect get _currentAnimatedRect {
    final step = _currentStep;
    if (step == null) return Rect.zero;
    return _boxRectAnimation?.value ?? step.normalizedRect;
  }

  Future<void> _setLanguage(String lang) async {
    final normalized = lang == 'kn' ? 'kn' : 'en';
    if (appLanguageNotifier.value == normalized) return;
    appLanguageNotifier.value = normalized;
    await StorageService.saveLanguage(normalized);
  }

  Future<void> _loadImageBytes(
    Uint8List bytes, {
    String extension = 'jpg',
    String? ocrTextOverride,
  }) async {
    setState(() {
      _isScanning = true;
      _imageBytes = bytes;
    });

    try {
      // Decode image to get intrinsic visual size (respects EXIF orientation).
      final decoded = await _decodeImageSize(bytes);
      if (!mounted) return;
      setState(() => _imageSize = decoded);

      // Run OCR unless caller already passed recognized text.
      var recognizedText = ocrTextOverride ?? '';
      if (recognizedText.isEmpty) {
        try {
          recognizedText = await OcrService.extractTextFromImage(
            bytes,
            extension: extension,
            language: _lang == 'kn' ? 'kan+eng' : 'eng+kan',
          );
        } catch (_) {
          recognizedText = '';
        }
      }

      if (!mounted) return;

      final match = FormMatcher.matchOcrText(recognizedText);
      if (match != null) {
        _applyTemplate(match.template, autoDetected: true, resetAnswers: false);
      } else {
        final detectedBank = FormMatcher.detectBankName(recognizedText);
        setState(() => _isScanning = false);
        await _showUnrecognizedFormDialog(
          recognizedText,
          detectedBankName: detectedBank,
        );
        return;
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_tr('scan_error')} $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<Size> _decodeImageSize(Uint8List bytes) {
    final completer = Completer<Size>();
    ui.decodeImageFromList(bytes, (ui.Image img) {
      completer.complete(Size(img.width.toDouble(), img.height.toDouble()));
      img.dispose();
    });
    return completer.future;
  }

  void _applyTemplate(
    FormTemplate template, {
    required bool autoDetected,
    bool resetAnswers = true,
  }) {
    setState(() {
      _activeTemplate = template;
      _isAutoDetected = autoDetected;
      _currentStepIndex = 0;
      if (resetAnswers) {
        _answers.clear();
      }
      _boxRectAnimation = null;
      _syncInputControllerToCurrentStep();
      _transformController.value = Matrix4.identity();
    });
  }

  void _syncInputControllerToCurrentStep() {
    final step = _currentStep;
    final value = step == null ? '' : (_answers[step.id] ?? '');
    _inputController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _goToStep(int newIndex) {
    final template = _activeTemplate;
    if (template == null || template.steps.isEmpty) return;
    final clamped = newIndex.clamp(0, template.steps.length - 1);
    if (clamped == _currentStepIndex) return;

    final fromRect = _currentAnimatedRect;
    final toRect = template.steps[clamped].normalizedRect;

    _saveCurrentInput();
    VoiceService.instance.stopSpeaking();

    setState(() {
      _currentStepIndex = clamped;
      _boxRectAnimation = RectTween(begin: fromRect, end: toRect).animate(
        CurvedAnimation(parent: _boxAnimController, curve: Curves.easeInOut),
      );
      _syncInputControllerToCurrentStep();
    });

    _boxAnimController.forward(from: 0);
    _autoPanToStep(toRect);
  }

  void _saveCurrentInput() {
    final step = _currentStep;
    if (step == null) return;
    _answers[step.id] = _inputController.text.trim();
  }

  /// Gently pans the viewport when zoomed in so the active box remains visible.
  void _autoPanToStep(Rect normalizedTarget) {
    if (_lastViewportSize.isEmpty || _imageSize.isEmpty) return;
    final scale = _transformController.value.getMaxScaleOnAxis();
    if (scale <= 1.05) return;

    final imageRect = FormMatcher.computeContainedImageRect(
      containerSize: _lastViewportSize,
      imageSize: _imageSize,
    );
    final screenRect = FormMatcher.denormalizeRect(normalizedTarget, imageRect);
    final targetCenter = screenRect.center;

    final dx = (_lastViewportSize.width / 2 - targetCenter.dx * scale).clamp(
      -_lastViewportSize.width * (scale - 1),
      0.0,
    );
    final dy = (_lastViewportSize.height / 2 - targetCenter.dy * scale).clamp(
      -_lastViewportSize.height * (scale - 1),
      0.0,
    );

    _transformController.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Future<void> _pickWithCamera() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final ext = picked.name.split('.').last;
      await _loadImageBytes(bytes, extension: ext);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_tr('scan_error')} $error')),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final ext = picked.name.split('.').last;
      await _loadImageBytes(bytes, extension: ext);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_tr('scan_error')} $error')),
        );
      }
    }
  }

  Future<void> _scanWithDocumentScanner() async {
    try {
      final pages = await document_scanner.scanDocumentImages();
      if (pages == null) {
        await _pickWithCamera();
        return;
      }
      if (pages.isEmpty) return;
      await _loadImageBytes(pages.first, extension: 'jpg');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr('scanner_fallback'))),
        );
      }
      await _pickWithCamera();
    }
  }

  Future<void> _showUnrecognizedFormDialog(
    String ocrText, {
    String? detectedBankName,
  }) async {
    if (!mounted) return;
    final isKn = _lang == 'kn';
    final title = detectedBankName != null
        ? (isKn
            ? '$detectedBankName ಫಾರ್ಮ್ ಪತ್ತೆಯಾಗಿದೆ'
            : '$detectedBankName Form Detected')
        : _tr('unrecognized_title');
    final body = detectedBankName != null
        ? (isKn
            ? '$detectedBankName ಫಾರ್ಮ್‌ಗೆ ನಿಖರವಾದ ಬಾಕ್ಸ್ ನಕ್ಷೆ ಇನ್ನೂ ಇಲ್ಲ. ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ ಪಠ್ಯದಿಂದ ಹಂತಗಳನ್ನು ಸ್ವಯಂ ರಚಿಸಬಹುದು ಅಥವಾ ಮಾದರಿ ಆಯ್ಕೆಮಾಡಬಹುದು.'
            : 'We do not have an exact box layout for $detectedBankName yet, so we did not apply a Canara/SBI layout. You can auto-generate steps from the scanned text or pick a template manually.')
        : _tr('unrecognized_body');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(body),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: _brandBlue),
              onPressed: () {
                Navigator.of(ctx).pop();
                final fallback = buildFallbackTemplateFromOcr(
                  ocrText,
                  detectedBankName: detectedBankName,
                );
                _applyTemplate(fallback, autoDetected: true);
              },
              icon: const Icon(Icons.auto_fix_high_rounded),
              label: Text(_tr('auto_sections')),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                _showTemplatePickerSheet();
              },
              icon: const Icon(Icons.list_alt_rounded),
              label: Text(_tr('pick_template')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTemplatePickerSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tr('pick_template'),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final template in guidedFormTemplates)
                ListTile(
                  leading: Icon(
                    Icons.description_rounded,
                    color: _activeTemplate?.id == template.id
                        ? _brandBlue
                        : Colors.grey.shade600,
                  ),
                  title: Text(
                    template.name(_lang),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${template.steps.length} ${_lang == 'kn' ? 'ಹಂತಗಳು' : 'steps'}',
                  ),
                  trailing: _activeTemplate?.id == template.id
                      ? const Icon(Icons.check_circle_rounded,
                          color: _brandBlue)
                      : null,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _applyTemplate(
                      template,
                      autoDetected: false,
                      resetAnswers: false,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _speakCurrentInstruction() async {
    final step = _currentStep;
    if (step == null) return;
    final spoken =
        '${step.title(_lang)}. ${step.instruction(_lang)}. ${step.hint(_lang)}';
    await VoiceService.instance.speak(
      spoken,
      language: _lang,
      onMissingVoice: (msg) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
        }
      },
    );
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await VoiceService.instance.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final started = await VoiceService.instance.startListening(
      language: _lang,
      onListeningState: (listening) {
        if (mounted) setState(() => _isListening = listening);
      },
      onResult: (words) {
        if (!mounted) return;
        setState(() {
          _inputController.value = TextEditingValue(
            text: words,
            selection: TextSelection.collapsed(offset: words.length),
          );
          _saveCurrentInput();
        });
      },
      onError: (err) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err)),
          );
        }
      },
    );
    if (!started && mounted) {
      setState(() => _isListening = false);
    }
  }

  FormCatalogueItem _resolveCatalogueItem(FormTemplate template) {
    if (template.catalogueFormTitle != null) {
      for (final item in formCatalogueList) {
        if (item.title == template.catalogueFormTitle) return item;
      }
    }
    // Lightweight fallback item for PDF export on custom/auto-scanned forms.
    return FormCatalogueItem(
      id: template.id,
      title: template.nameEn,
      category: 'Scanned Form',
      summary: 'Guided scanned form draft',
      icon: Icons.document_scanner_rounded,
      fields: [
        for (final step in template.steps)
          FormFieldItem(
            label: step.titleEn,
            help: step.instructionEn,
            hint: step.hintEn,
            example: step.exampleEn,
            keyboardType: step.keyboardType,
            validationRules: const [
              FormValidationRule(type: FormValidationType.none),
            ],
          ),
      ],
      documents: const [],
      officialSourceUrl: '',
      lastCheckedDate: '2026-12-24',
      letterPurpose: 'application submitted using the guided form scanner',
    );
  }

  Map<String, String> _buildExportAnswers(FormTemplate template) {
    final mapped = <String, String>{};
    for (final step in template.steps) {
      final value = (_answers[step.id] ?? '').trim();
      if (value.isEmpty) continue;
      final key = step.catalogueFieldLabel ?? step.titleEn;
      mapped[key] = value;
    }
    return mapped;
  }

  Future<void> _saveDraft() async {
    final template = _activeTemplate;
    if (template == null) return;
    _saveCurrentInput();

    final formItem = _resolveCatalogueItem(template);
    final draft = SavedDraft(
      formTitle: formItem.title,
      answers: _buildExportAnswers(template),
      nextQuestionIndex: _currentStepIndex,
      lastUpdated: DateTime.now(),
      hasSaveConsent: true,
    );
    await StorageService.saveDraft(draft);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_tr('draft_saved')),
          backgroundColor: const Color(0xFF15803D),
        ),
      );
    }
  }

  Future<void> _exportPdf() async {
    final template = _activeTemplate;
    if (template == null || _isExporting) return;
    _saveCurrentInput();

    setState(() => _isExporting = true);
    try {
      final formItem = _resolveCatalogueItem(template);
      await PdfExportService.sharePdf(
        form: formItem,
        answers: _buildExportAnswers(template),
        language: _lang,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_tr('pdf_failed')} $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _showFinishSummarySheet() async {
    final template = _activeTemplate;
    if (template == null) return;
    _saveCurrentInput();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _tr('summary_title'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF172B3A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _tr('summary_subtitle'),
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: template.steps.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final step = template.steps[index];
                    final val = (_answers[step.id] ?? '').trim();
                    final filled = val.isNotEmpty;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: filled
                            ? const Color(0xFFF0FDF4)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: filled
                              ? const Color(0xFF86EFAC)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            filled
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: filled
                                ? const Color(0xFF16A34A)
                                : Colors.grey.shade400,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${index + 1}. ${step.title(_lang)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  filled ? val : _tr('not_filled'),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: filled
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: filled
                                        ? const Color(0xFF0F172A)
                                        : Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              _goToStep(index);
                            },
                            child: Text(_tr('edit_step')),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        await _saveDraft();
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.save_rounded),
                      label: Text(_tr('save_local_draft')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _brandBlue,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _isExporting
                          ? null
                          : () async {
                              await _exportPdf();
                            },
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      label: Text(_tr('export_pdf')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        final template = _activeTemplate;
        final totalSteps = template?.steps.length ?? 0;
        final progress =
            totalSteps == 0 ? 0.0 : (_currentStepIndex + 1) / totalSteps;
        final pct = (progress * 100).round();

        return Scaffold(
          backgroundColor: _viewportBg,
          appBar: _buildAppBar(lang),
          body: Column(
            children: [
              // Detection & Progress Banner
              _buildDetectionBanner(template, totalSteps, progress, pct, lang),

              // Middle: Interactive Scanned Form Viewport + CG Overlay
              Expanded(
                child: _buildViewport(template, lang),
              ),

              // Bottom: Step-by-Step Guidance Card
              if (template != null && _currentStep != null)
                _buildGuidanceSheet(template, _currentStep!, totalSteps, lang),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(String lang) {
    final isKn = lang == 'kn';
    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF172B3A),
      elevation: 0.6,
      titleSpacing: 4,
      title: Row(
        children: [
          const Icon(
            Icons.description_outlined,
            color: _brandBlue,
            size: 22,
          ),
          const SizedBox(width: 6),
          const Text(
            'FormSaathi',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 19,
              color: Color(0xFF172B3A),
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
      actions: [
        // Compact strict bilingual pill toggle: English | ಕನ್ನಡ ONLY
        Container(
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFEDF2F6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LangPillOption(
                label: GuidedFormStrings.get('lang_en', lang),
                selected: !isKn,
                onTap: () => _setLanguage('en'),
              ),
              _LangPillOption(
                label: GuidedFormStrings.get('lang_kn', lang),
                selected: isKn,
                onTap: () => _setLanguage('kn'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetectionBanner(
    FormTemplate? template,
    int totalSteps,
    double progress,
    int pct,
    String lang,
  ) {
    final prefix = template == null
        ? ''
        : template.isFallbackGenerated
            ? '${_tr('detected_from_scan')}: '
            : _isAutoDetected
                ? '${_tr('auto_detected')}: '
                : '${_tr('manual_template')}: ';

    final statusText = template == null
        ? _tr('no_template_selected')
        : '$prefix${template.shortName(lang)} • ${GuidedFormStrings.stepProgress(_currentStepIndex, totalSteps, lang)}';

    return Material(
      color: const Color(0xFFF6F9FB),
      child: InkWell(
        onTap: template == null ? null : _showTemplatePickerSheet,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300, width: 0.7),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.article_outlined,
                    size: 16,
                    color: _brandBlue,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F3342),
                      ),
                    ),
                  ),
                  if (template != null)
                    const Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: Color(0xFF5A6B7A),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: _progressTrack,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(_brandBlue),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$pct%',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _brandBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewport(FormTemplate? template, String lang) {
    if (_imageBytes == null) {
      return _buildEmptyScanState(lang);
    }

    return Stack(
      children: [
        // Zoomable / Pannable form photo + synchronized CG overlay
        LayoutBuilder(
          builder: (context, constraints) {
            final containerSize = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            _lastViewportSize = containerSize;
            final imageRect = _imageSize.isEmpty
                ? (Offset.zero & containerSize)
                : FormMatcher.computeContainedImageRect(
                    containerSize: containerSize,
                    imageSize: _imageSize,
                  );

            return InteractiveViewer(
              transformationController: _transformController,
              minScale: 1.0,
              maxScale: 4.0,
              boundaryMargin: const EdgeInsets.all(80),
              child: SizedBox(
                width: containerSize.width,
                height: containerSize.height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      _imageBytes!,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                    if (template != null && template.steps.isNotEmpty)
                      IgnorePointer(
                        child: CustomPaint(
                          painter: FormOverlayPainter(
                            steps: template.steps,
                            currentStepIndex: _currentStepIndex,
                            animatedActiveRect: _currentAnimatedRect,
                            imageRect: imageRect,
                            language: lang,
                          ),
                        ),
                      ),
                    // Invisible hit targets so tapping any section box jumps to it
                    if (template != null)
                      for (var i = 0; i < template.steps.length; i++)
                        _buildSectionTapTarget(
                          template.steps[i].normalizedRect,
                          imageRect,
                          () => _goToStep(i),
                        ),
                  ],
                ),
              ),
            );
          },
        ),

        // OCR loading overlay
        if (_isScanning)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.55),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: _brandBlue),
                      const SizedBox(height: 12),
                      Text(
                        _tr('scanning_ocr'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF172B3A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // Top-right compact viewport actions (Rescan + Reset Zoom)
        Positioned(
          top: 10,
          right: 10,
          child: Row(
            children: [
              if (_currentScale > 1.05)
                _ViewportChipButton(
                  icon: Icons.fit_screen_rounded,
                  tooltip: _tr('reset_zoom'),
                  onTap: () {
                    _transformController.value = Matrix4.identity();
                  },
                ),
              const SizedBox(width: 6),
              _ViewportChipButton(
                icon: Icons.camera_alt_outlined,
                tooltip: _tr('rescan'),
                onTap: _showScanOptionsSheet,
              ),
            ],
          ),
        ),

        // Subtle interaction tip pill at bottom-left of viewport
        if (template != null && !_isScanning)
          Positioned(
            bottom: 8,
            left: 10,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _tr('tap_box_tip'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSectionTapTarget(
    Rect normalizedRect,
    Rect imageRect,
    VoidCallback onTap,
  ) {
    final screenRect = FormMatcher.denormalizeRect(normalizedRect, imageRect);
    return Positioned(
      left: screenRect.left,
      top: screenRect.top,
      width: screenRect.width,
      height: screenRect.height,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
      ),
    );
  }

  Widget _buildEmptyScanState(String lang) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF363F49),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF22D3EE).withValues(alpha: 0.4),
              width: 1.4,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF22D3EE).withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  color: Color(0xFF22D3EE),
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _tr('empty_title'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _tr('empty_subtitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0E7490),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _scanWithDocumentScanner,
                  icon: const Icon(Icons.document_scanner_rounded),
                  label: Text(_tr('enhanced_scan')),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _pickWithCamera,
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text(_tr('take_photo')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _pickFromGallery,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(_tr('choose_gallery')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showScanOptionsSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.document_scanner_rounded),
              title: Text(_tr('enhanced_scan')),
              onTap: () {
                Navigator.of(ctx).pop();
                _scanWithDocumentScanner();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: Text(_tr('take_photo')),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickWithCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(_tr('choose_gallery')),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_alt_rounded),
              title: Text(_tr('change_template')),
              onTap: () {
                Navigator.of(ctx).pop();
                _showTemplatePickerSheet();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidanceSheet(
    FormTemplate template,
    FormSectionStep step,
    int totalSteps,
    String lang,
  ) {
    final isFirst = _currentStepIndex == 0;
    final isLast = _currentStepIndex == totalSteps - 1;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Step heading + speak button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      GuidedFormStrings.stepHeading(
                        _currentStepIndex,
                        totalSteps,
                        step.title(lang),
                        lang,
                      ),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF10202E),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _tr('speak_instruction'),
                    visualDensity: VisualDensity.compact,
                    onPressed: _speakCurrentInstruction,
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      color: _brandBlue,
                      size: 21,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Instruction row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.touch_app_rounded,
                      size: 16,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF233746),
                          height: 1.32,
                        ),
                        children: [
                          TextSpan(
                            text: '${_tr('write_here')}: ',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: step.instruction(lang)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Hint line
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
                      color: Color(0xFFCA8A04),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${_tr('hint')}: ${step.hint(lang)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF475569),
                        height: 1.28,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Light example chip
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _cyanTint,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF22D3EE).withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    '${_tr('example')}: ${step.example(lang)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0E7490),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Input field + Voice Mic button
              TextField(
                controller: _inputController,
                keyboardType: step.keyboardType,
                onChanged: (val) => _answers[step.id] = val.trim(),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: step.placeholder(lang),
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _brandBlue, width: 1.6),
                  ),
                  suffixIcon: IconButton(
                    tooltip: _isListening
                        ? _tr('listening')
                        : _tr('voice_input'),
                    onPressed: _toggleVoiceInput,
                    icon: Icon(
                      _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: _isListening ? Colors.red.shade600 : _brandBlue,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Bottom action bar: Previous | NEXT → / Finish & Save
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1F3342),
                        side: const BorderSide(color: Color(0xFF94A3B8)),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: isFirst
                          ? null
                          : () => _goToStep(_currentStepIndex - 1),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: Text(
                        _tr('previous'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _brandBlue,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: isLast
                          ? _showFinishSummarySheet
                          : () => _goToStep(_currentStepIndex + 1),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              isLast ? _tr('finish_save') : _tr('next'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            isLast
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangPillOption extends StatelessWidget {
  const _LangPillOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1B5E83) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}

class _ViewportChipButton extends StatelessWidget {
  const _ViewportChipButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.58),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        icon: Icon(icon, color: Colors.white, size: 19),
        onPressed: onTap,
      ),
    );
  }
}
