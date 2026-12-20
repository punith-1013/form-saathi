import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_saathi/data/form_catalogue_data.dart';
import 'package:form_saathi/models/bank_form_template.dart';
import 'package:form_saathi/services/bank_template_questions.dart';
import 'package:form_saathi/services/pdf_export_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final form = formCatalogueList.firstWhere(
    (f) => f.id == 'bank_savings_account',
  );

  test('selects only the matching bank and preserves field values', () {
    final answers = {
      'Bank and branch': 'Bank: Bank of Baroda\nBranch: TEST BRANCH\nCity: Bengaluru\nDistrict: Bengaluru\nIFSC: BARB0000001',
      'Full name': 'Asha Kumar',
      'Gender': 'Female',
      'Account type requested': 'Regular savings account',
    };
    final template = BankFormTemplates.resolve(form, answers)!;
    expect(template.bank, 'Bank of Baroda');
    expect(template.valueFor('branch', answers), 'TEST BRANCH');
    expect(template.valueFor('name', answers), 'Asha Kumar');
    expect(template.valueFor('gender:Female', answers), 'X');
    expect(template.valueFor('gender:Male', answers), isEmpty);
    expect(template.valueFor('regular', answers), 'X');
    expect(
      BankFormTemplates.resolve(form, {
        'Bank and branch': 'Bank: Unknown Bank',
      }),
      isNull,
    );
  });

  test(
    'all source pages are bundled and positions stay on their pages',
    () async {
      for (final template in BankFormTemplates.all) {
        for (var page = 0; page < template.pages; page++) {
          final bytes = await rootBundle.load(template.imagePath(page));
          expect(bytes.lengthInBytes, greaterThan(100));
        }
        for (final slot in template.slots) {
          expect(slot.page, inInclusiveRange(0, template.pages - 1));
          expect(slot.x + slot.width, lessThanOrEqualTo(template.imageWidth));
          expect(slot.y + slot.height, lessThanOrEqualTo(template.imageHeight));
        }
        if (template.formId == 'bank_savings_account') {
          expect(bankTemplateQuestions(template), isNotEmpty);
        }
      }
    },
  );

  test('selects the bank and service together and fills cash amounts', () {
    final deposit = formCatalogueList.firstWhere((f) => f.id == 'deposit_cash');
    final answers = {
      'Bank and branch': 'Bank: IDFC FIRST Bank\nBranch: Bengaluru',
      'Account holder name': 'Asha Kumar',
      'Account number': '1234567890',
      'Account type': 'Savings',
      'Deposit amount (INR)': '125000',
      'PAN card number': 'ABCDE1234F',
    };
    final template = BankFormTemplates.resolve(deposit, answers)!;
    expect(
      template.valueFor('amountWords', answers),
      'One Lakh Twenty Five Thousand',
    );
    expect(template.valueFor('check/Account type=Savings', answers), 'X');
    expect(template.valueFor('field/PAN card number', answers), 'ABCDE1234F');
    expect(
      bankTemplateQuestions(template, answers).map((q) => q.label),
      contains('PAN card number'),
    );
    final smallDeposit = {...answers, 'Deposit amount (INR)': '1000'};
    expect(template.valueFor('field/PAN card number', smallDeposit), isEmpty);
    expect(
      bankTemplateQuestions(template, smallDeposit).map((q) => q.label),
      isNot(contains('PAN card number')),
    );
    expect(BankFormTemplates.resolve(form, answers), isNull);
  });

  test('Axis closure fills only the chosen settlement method', () {
    final close = formCatalogueList.firstWhere(
      (f) => f.id == 'close_bank_account',
    );
    final answers = {
      'Bank and branch': 'Bank: Axis Bank\nBranch: Bengaluru',
      'Balance settlement mode': 'Transfer to Axis Bank',
      'Axis settlement account number': '1234567890',
      'Settlement account number': '9999999999',
    };
    final template = BankFormTemplates.resolve(close, answers)!;
    expect(
      template.valueFor('field/Axis settlement account number', answers),
      '1234567890',
    );
    expect(
      template.valueFor('field/Settlement account number', answers),
      isEmpty,
    );
    expect(
      bankTemplateQuestions(template, answers).map((q) => q.label),
      isNot(contains('Settlement IFSC code')),
    );
    expect(
      bankTemplateQuestions(template, answers).map((q) => q.label),
      contains('Axis settlement account number'),
    );
  });

  test('exports a bank source draft as a PDF', () async {
    final bytes = await PdfExportService.buildDraftPdf(
      form: form,
      answers: {
        'Bank and branch': 'Bank: Bank of Baroda\nBranch: TEST BRANCH',
        'Full name': 'Asha Kumar',
        'Date of birth': '01/01/2000',
        'Aadhaar number': '123456789012',
      },
      language: 'en',
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    final template = BankFormTemplates.resolve(form, {
      'Bank and branch': 'Bank: Bank of Baroda\nBranch: TEST BRANCH',
    })!;
    final unplaced = template.unplacedAnswers(form, {
      'Full name': 'Asha Kumar',
      'Aadhaar number': '123456789012',
    });
    expect(unplaced.containsKey('Full name'), isFalse);
    expect(unplaced['Aadhaar number'], '123456789012');
    final pageCount = RegExp(r'/Type\s*/Page\b')
        .allMatches(latin1.decode(bytes, allowInvalid: true))
        .length;
    expect(pageCount, greaterThan(template.pages));
  });
}
