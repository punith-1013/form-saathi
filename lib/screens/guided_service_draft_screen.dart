import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/pdf_export_service.dart';
import '../services/voice_service.dart';
import 'filled_pdf_preview_screen.dart';

/// Guided preparation sheet for combinations without a mapped source form.
class GuidedServiceDraftScreen extends StatefulWidget {
  const GuidedServiceDraftScreen({
    super.key,
    required this.form,
    required this.branch,
  });
  final FormCatalogueItem form;
  final String branch;

  @override
  State<GuidedServiceDraftScreen> createState() =>
      _GuidedServiceDraftScreenState();
}

class _GuidedServiceDraftScreenState extends State<GuidedServiceDraftScreen> {
  final answers = <String, String>{};
  int index = 0;
  bool listening = false;
  bool exporting = false;
  late final List<FormFieldItem> fields = widget.form.fields
      .where(
        (f) =>
            f.label != 'Bank and branch' &&
            f.label != 'Does the bank require a form for this request?',
      )
      .toList();

  @override
  void dispose() {
    VoiceService.instance.stopListening();
    VoiceService.instance.stopSpeaking();
    super.dispose();
  }

  Future<void> edit() async {
    final field = fields[index];
    var value = answers[field.label] ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(field.label),
        content: field.options.isNotEmpty
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in field.options)
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, option),
                      child: Text(option),
                    ),
                ],
              )
            : TextFormField(
                initialValue: value,
                keyboardType: field.keyboardType,
                onChanged: (text) => value = text,
                decoration: InputDecoration(hintText: field.hint),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, value.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (mounted && result != null) {
      setState(() => answers[field.label] = result);
    }
  }

  Future<void> voice() async {
    if (listening) {
      await VoiceService.instance.stopListening();
      if (mounted) setState(() => listening = false);
      return;
    }
    final label = fields[index].label;
    final started = await VoiceService.instance.startListening(
      language: appLanguageNotifier.value,
      onResult: (words) {
        if (mounted) setState(() => answers[label] = words);
      },
      onListeningState: (active) {
        if (mounted) setState(() => listening = active);
      },
    );
    if (!started && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Voice input is unavailable. Please type your details.',
          ),
        ),
      );
    }
  }

  Future<void> finish() async {
    setState(() => exporting = true);
    try {
      final data = {...answers, 'Bank and branch': widget.branch};
      final bytes = await PdfExportService.buildDraftPdf(
        form: widget.form,
        answers: data,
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
          const SnackBar(content: Text('Could not create the draft PDF.')),
        );
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kn = appLanguageNotifier.value == 'kn';
    if (fields.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.form.title)),
        body: const Center(
          child: Text('No fields are available for this service.'),
        ),
      );
    }
    final field = fields[index];
    return Scaffold(
      appBar: AppBar(title: Text(kn ? 'ಮಾರ್ಗದರ್ಶಿ ಕರಡು' : 'Guided draft')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.form.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(widget.branch),
              Text(
                kn
                    ? 'ಮಾದರಿ ಕರಡು · ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ಫಾರ್ಮ್ ಅಲ್ಲ'
                    : 'Generated draft · Not an official bank form',
              ),
              const SizedBox(height: 12),
              Text('Step ${index + 1} / ${fields.length}'),
              LinearProgressIndicator(value: (index + 1) / fields.length),
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F7FA),
                      border: Border.all(
                        color: const Color(0xFF00A9BD),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          field.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 19,
                            color: Color(0xFF164E63),
                          ),
                        ),
                        Text(
                          answers[field.label] ?? field.hint,
                          style: const TextStyle(color: Color(0xFF164E63)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: edit,
                icon: const Icon(Icons.edit),
                label: Text(kn ? 'ವಿವರಗಳನ್ನು ನಮೂದಿಸಿ' : 'Fill this section'),
              ),
              TextButton.icon(
                onPressed: voice,
                icon: Icon(listening ? Icons.stop : Icons.mic),
                label: Text(kn ? 'ಧ್ವನಿ ನಮೂದು' : 'Voice input'),
              ),
              TextButton(
                onPressed: () => VoiceService.instance.speak(
                  field.help,
                  language: appLanguageNotifier.value,
                ),
                child: Text(kn ? 'ಓದಿ ಹೇಳಿ' : 'Read instruction'),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: index == 0
                          ? null
                          : () => setState(() => index--),
                      child: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: exporting
                          ? null
                          : () {
                              if (index == fields.length - 1) {
                                finish();
                              } else {
                                setState(() => index++);
                              }
                            },
                      child: Text(
                        index == fields.length - 1 ? 'Export PDF' : 'Next',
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
