import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_saathi/data/form_catalogue_data.dart';
import 'package:form_saathi/data/published_bank_forms.dart';
import 'package:form_saathi/models/bank_form_template.dart';
import 'package:form_saathi/services/bank_template_questions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'published documents are bundled and match catalogue services',
    () async {
      for (final form in publishedBankForms) {
        final bytes = await rootBundle.load(form.asset);
        expect(bytes.buffer.asUint8List(bytes.offsetInBytes, 4), [
          37,
          80,
          68,
          70,
        ]);
        expect(
          formCatalogueList.any((item) => item.id == form.serviceId),
          isTrue,
        );
      }
    },
  );

  test('IDFC transfer fills only the selected transfer type and amount', () {
    final form = formCatalogueList.firstWhere(
      (f) => f.id == 'neft_rtgs_transfer',
    );
    final answers = {
      'Bank and branch': 'Bank: IDFC FIRST Bank\nBranch: Bengaluru',
      'Transfer type': 'NEFT',
      'Transfer amount (INR)': '25000',
      'Beneficiary full name': 'Asha Kumar',
    };
    final template = BankFormTemplates.resolve(form, answers)!;
    expect(template.valueFor('check/Transfer type=NEFT', answers), 'X');
    expect(template.valueFor('check/Transfer type=RTGS', answers), isEmpty);
    expect(template.valueFor('amountWords', answers), 'Twenty Five Thousand');
    expect(
      template.valueFor('field/Beneficiary full name', answers),
      'Asha Kumar',
    );
  });

  test('Canara cancellation omits previous nominee data', () {
    final form = formCatalogueList.firstWhere(
      (f) => f.id == 'update_nomination',
    );
    final answers = {
      'Bank and branch': 'Bank: Canara Bank\nBranch: Bengaluru',
      'Nomination action': 'Cancel',
      'Nominee full name': 'Asha Kumar',
    };
    final template = BankFormTemplates.resolve(form, answers)!;
    expect(template.valueFor('check/Nomination action=Cancel', answers), 'X');
    expect(template.valueFor('field/Nominee full name', answers), isEmpty);
    expect(
      bankTemplateQuestions(template, answers).map((q) => q.label),
      isNot(contains('Nominee full name')),
    );
  });

  test('IDFC new customers do not receive the existing-customer FD layout', () {
    final form = formCatalogueList.firstWhere(
      (f) => f.id == 'open_fixed_deposit',
    );
    final resolved = BankFormTemplates.resolve(form, {
      'Bank and branch': 'Bank: IDFC FIRST Bank\nBranch: Bengaluru',
      'IDFC deposit customer type': 'New to bank',
    });
    expect(resolved?.folder, isNot('idfc_fd'));
    expect(resolved?.folder, 'idfc_fd_new');
  });
}
