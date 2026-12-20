import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/bank_form_template.dart';
import '../models/form_catalogue_model.dart';

/// A page from the bank's source document with the applicant's answers overlaid.
class BankSourcePage extends StatelessWidget {
  const BankSourcePage({
    super.key,
    required this.template,
    required this.page,
    required this.answers,
  });
  final BankFormTemplate template;
  final int page;
  final Map<String, String> answers;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: template.imageWidth / template.imageHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                template.imagePath(page),
                fit: BoxFit.fill,
                cacheWidth: 1600,
                errorBuilder: (_, _, _) =>
                    const Center(child: Text('Form page could not be loaded.')),
              ),
              for (final slot in template.slots.where((s) => s.page == page))
                if (template.valueFor(slot.key, answers).isNotEmpty)
                  Positioned(
                    left: slot.x / template.imageWidth * width,
                    top: slot.y / template.imageHeight * height,
                    width: slot.width / template.imageWidth * width,
                    height: slot.height / template.imageHeight * height,
                    child: Align(
                      alignment: slot.isMark
                          ? Alignment.center
                          : Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: slot.isMark
                            ? Alignment.center
                            : Alignment.centerLeft,
                        child: Text(
                          slot.preserveCase
                              ? template.valueFor(slot.key, answers)
                              : template
                                    .valueFor(slot.key, answers)
                                    .toUpperCase(),
                          maxLines: 1,
                          style: TextStyle(
                            color: const Color(0xff142a4c),
                            fontSize:
                                slot.height /
                                template.imageHeight *
                                height *
                                .72,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class BankSourceFormPreview extends StatelessWidget {
  const BankSourceFormPreview({
    super.key,
    required this.template,
    required this.form,
    required this.answers,
    this.onEdit,
    required this.textColor,
    required this.surfaceColor,
  });
  final BankFormTemplate template;
  final FormCatalogueItem form;
  final Map<String, String> answers;
  final ValueChanged<int>? onEdit;
  final Color textColor, surfaceColor;

  void _openPage(BuildContext context, int page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text('${template.bank} · ${page + 1}/${template.pages}'),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: BankSourcePage(
                template: template,
                page: page,
                answers: answers,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${template.bank} · ${t(form.title)}',
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          t(
            'Source form preview. Only mapped fields are filled. Check blank sections, declarations and signatures with the bank.',
          ),
          style: TextStyle(color: textColor),
        ),
        const SizedBox(height: 12),
        for (var page = 0; page < template.pages; page++)
          Card(
            color: surfaceColor,
            child: ExpansionTile(
              key: PageStorageKey('${template.folder}-$page'),
              initiallyExpanded: page == 0,
              title: Text(
                '${t('Form page')} ${page + 1} / ${template.pages}',
                style: TextStyle(color: textColor),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: InkWell(
                    onTap: () => _openPage(context, page),
                    child: BankSourcePage(
                      template: template,
                      page: page,
                      answers: answers,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openPage(context, page),
                  icon: const Icon(Icons.zoom_in),
                  label: Text(t('Enlarge page')),
                ),
              ],
            ),
          ),
        if (onEdit != null) ...[
          const SizedBox(height: 12),
          Text(
            t('Edit collected answers'),
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          for (var i = 0; i < form.fields.length; i++)
            ListTile(
              title: Text(
                t(form.fields[i].label),
                style: TextStyle(color: textColor),
              ),
              subtitle: Text(
                answers[form.fields[i].label]?.isNotEmpty == true
                    ? answers[form.fields[i].label]!
                    : t('Not answered'),
                style: TextStyle(color: textColor),
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => onEdit!(i),
            ),
        ],
      ],
    );
  }
}
