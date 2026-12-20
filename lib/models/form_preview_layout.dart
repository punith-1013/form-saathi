import 'form_catalogue_model.dart';

/// A field keeps its original index so the guided form can edit it.
class PreviewField {
  const PreviewField(this.index, this.field);
  final int index;
  final FormFieldItem field;
}

class PreviewSection {
  const PreviewSection(this.title, this.fields);
  final String title;
  final List<PreviewField> fields;
}

/// Organizes the catalogue fields into sections for the screen and PDF.
List<PreviewSection> formPreviewSections(FormCatalogueItem form) {
  final groups = <String, List<PreviewField>>{};
  for (var i = 0; i < form.fields.length; i++) {
    final field = form.fields[i];
    final label = field.label.toLowerCase();
    // Confirmation is used while entering details and need not be printed twice.
    if (label.startsWith('confirm ')) continue;
    final String section;
    if (label.contains('beneficiary')) {
      section = 'Beneficiary details';
    } else if (label.contains('bank and branch') || label.contains('ifsc')) {
      section = 'Bank and branch details';
    } else if (label.contains('account number') ||
        label.contains('account type') ||
        label.contains('account holder')) {
      section = 'Account details';
    } else if (label.contains('name') ||
        label.contains('birth') ||
        label.contains('mobile') ||
        label.contains('address') ||
        label.contains('pin code') ||
        label.contains('aadhaar') ||
        label.contains('pan card') ||
        label.contains('nominee') ||
        label.contains('district') ||
        label.contains('taluk')) {
      section = 'Applicant details';
    } else {
      section = 'Request details';
    }
    groups.putIfAbsent(section, () => []).add(PreviewField(i, field));
  }
  return groups.entries
      .map((entry) => PreviewSection(entry.key, entry.value))
      .toList();
}
