import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../data/published_bank_forms.dart';
import '../models/form_catalogue_model.dart';
import '../models/form_preview_layout.dart';
import '../models/bank_form_template.dart';
import 'bank_source_form_preview.dart';
import 'bank_reference_fill_screen.dart';

/// The filled form shown before export. Each field opens the guided editor.
class FilledFormPreview extends StatelessWidget {
  const FilledFormPreview({
    super.key,
    required this.form,
    required this.answers,
    this.onEdit,
    required this.textColor,
    required this.surfaceColor,
    required this.accentColor,
    required this.textScale,
    required this.highContrast,
  });

  final FormCatalogueItem form;
  final Map<String, String> answers;
  final ValueChanged<int>? onEdit;
  final Color textColor;
  final Color surfaceColor;
  final Color accentColor;
  final double textScale;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final source = BankFormTemplates.resolve(form, answers);
    if (source != null) {
      return BankSourceFormPreview(
        template: source,
        form: form,
        answers: answers,
        onEdit: onEdit,
        textColor: textColor,
        surfaceColor: surfaceColor,
      );
    }
    final borderColor = highContrast
        ? Colors.black
        : accentColor.withValues(alpha: 0.45);
    final sections = formPreviewSections(form);
    final references = publishedFormsFor(
      form.id,
      answers['Bank and branch'] ?? '',
    );
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border.all(color: borderColor, width: highContrast ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('FormSaathi sample form'),
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12 * textScale,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  t(form.title),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 22 * textScale,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  t(
                    onEdit == null
                        ? 'Review the completed fields below.'
                        : 'Tap a field to edit its value.',
                  ),
                  style: TextStyle(color: textColor, fontSize: 12 * textScale),
                ),
                if (form.category == 'Banking') ...[
                  const SizedBox(height: 6),
                  Text(
                    t(
                      'A verified source layout is not available for this bank. This is a general sample.',
                    ),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12 * textScale,
                    ),
                  ),
                  for (final reference in references)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      label: Text('${t('Place answers on bank form')}: ${reference.title}'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BankReferenceFillScreen(
                            form: reference,
                            answers: answers,
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          for (final section in sections) ...[
            Container(
              color: accentColor.withValues(alpha: highContrast ? 0.16 : 0.09),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                t(section.title),
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15 * textScale,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      constraints.maxWidth >= 560 && textScale <= 1.25 ? 2 : 1;
                  return Column(
                    children: [
                      for (var i = 0; i < section.fields.length; i += columns)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var j = 0; j < columns; j++) ...[
                                if (j > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: i + j < section.fields.length
                                      ? _PreviewBox(
                                          field: section.fields[i + j],
                                          value:
                                              answers[section
                                                  .fields[i + j]
                                                  .field
                                                  .label] ??
                                              '',
                                          onEdit: onEdit,
                                          textColor: textColor,
                                          accentColor: accentColor,
                                          borderColor: borderColor,
                                          textScale: textScale,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: Row(
              children: [
                for (final label in ['Applicant signature', 'Date']) ...[
                  if (label == 'Date') const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 22),
                        Divider(color: borderColor, height: 1),
                        const SizedBox(height: 5),
                        Text(
                          t(label),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12 * textScale,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewBox extends StatelessWidget {
  const _PreviewBox({
    required this.field,
    required this.value,
    required this.onEdit,
    required this.textColor,
    required this.accentColor,
    required this.borderColor,
    required this.textScale,
  });

  final PreviewField field;
  final String value;
  final ValueChanged<int>? onEdit;
  final Color textColor;
  final Color accentColor;
  final Color borderColor;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onEdit != null,
      child: InkWell(
        onTap: onEdit == null ? null : () => onEdit!(field.index),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(field.field.label),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12 * textScale,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value.trim().isEmpty ? t('Not answered') : value,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15 * textScale,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (onEdit != null) ...[
                const SizedBox(width: 5),
                Icon(Icons.edit_outlined, size: 16, color: accentColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
