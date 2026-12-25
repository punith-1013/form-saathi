import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../data/form_catalogue_data.dart';
import '../data/published_bank_forms.dart';

/// Read-only originals. Filled drafts remain in the normal review workflow.
class PublishedBankFormList extends StatefulWidget {
  const PublishedBankFormList({super.key, required this.serviceId});
  final String serviceId;

  @override
  State<PublishedBankFormList> createState() => _PublishedBankFormListState();
}

class _PublishedBankFormListState extends State<PublishedBankFormList> {
  String? selectedBank;

  @override
  Widget build(BuildContext context) {
    final forms = publishedBankForms
        .where((f) => f.supports(widget.serviceId))
        .toList();
    if (forms.isEmpty) return const SizedBox.shrink();
    final banks = forms.map((f) => f.bank).toSet().toList()..sort();
    final activeBank = banks.contains(selectedBank) ? selectedBank : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('Published bank forms'),
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              t(
                'View the bank’s original form. Guided filling is available for mapped bank and service combinations.',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: activeBank ?? '',
              decoration: InputDecoration(labelText: t('Bank')),
              isExpanded: true,
              items: [
                DropdownMenuItem(value: '', child: Text(t('All banks'))),
                for (final bank in banks)
                  DropdownMenuItem(value: bank, child: Text(bank)),
              ],
              onChanged: (value) => setState(() {
                selectedBank = value == '' ? null : value;
              }),
            ),
            for (final form in forms.where((f) => activeBank == null || f.bank == activeBank))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.picture_as_pdf_rounded),
                title: Text('${form.bank} · ${form.title}'),
                subtitle: Text(form.note),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PublishedFormPreview(form: form),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PublishedFormPreview extends StatefulWidget {
  const PublishedFormPreview({super.key, required this.form});
  final PublishedBankForm form;
  @override
  State<PublishedFormPreview> createState() => _PublishedFormPreviewState();
}

class _PublishedFormPreviewState extends State<PublishedFormPreview> {
  late final Future<Uint8List> bytes = rootBundle
      .load(widget.form.asset)
      .then(
        (data) =>
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.form.title)),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(widget.form.note),
        ),
        Expanded(
          child: FutureBuilder<Uint8List>(
            future: bytes,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Could not open this form.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return PdfPreview(
                build: (_) async => snapshot.data!,
                useActions: false,
                allowPrinting: false,
                allowSharing: false,
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                dynamicLayout: false,
              );
            },
          ),
        ),
      ],
    ),
  );
}
