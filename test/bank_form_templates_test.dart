import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_saathi/data/form_catalogue_data.dart';
import 'package:form_saathi/models/bank_form_template.dart';
import 'package:form_saathi/models/form_catalogue_model.dart';
import 'package:form_saathi/services/bank_guided_adapter.dart';
import 'package:form_saathi/services/pdf_export_service.dart';

FormCatalogueItem _itemById(String id) {
  return formCatalogueList.firstWhere(
    (item) => item.id == id,
    orElse: () => FormCatalogueItem(
      id: id,
      title: id,
      category: 'Banking Services',
      summary: 'Test form',
      icon: Icons.account_balance_rounded,
      fields: const [],
      documents: const [],
      officialSourceUrl: '',
      lastCheckedDate: '2026-12-24',
      letterPurpose: id,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'PDF uses the selected source template even for a shared request form',
    () async {
      final bank = BankFormTemplates.resolve(
        _itemById('bank_savings_account'),
        {'Select Bank': 'Bank of Baroda'},
      )!;
      final answers = BankGuidedAdapter.buildAnswersForExport(bank, {
        'name': 'Test Applicant',
        'branch': 'Test Branch',
      });
      expect(bank.valueFor('name', answers), 'Test Applicant');
      final bytes = await PdfExportService.buildDraftPdf(
        form: _itemById('update_mobile_number'),
        answers: answers,
        language: 'en',
        selectedBankTemplate: bank,
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    },
  );

  group('BankFormTemplates automatic resolution', () {
    test('Canara cash services use their published slips', () {
      for (final entry in const {
        'deposit_cash': 'canara_deposit',
        'withdraw_cash': 'canara_withdraw',
      }.entries) {
        final template = BankFormTemplates.resolve(_itemById(entry.key), {
          'Select Bank': 'Canara Bank',
        });
        expect(template?.folder, entry.value);
        expect(template!.slots, isNotEmpty);
        expect(template.sourceUrl, contains('canarabank.bank.in'));
      }
    });
    test('resolves Bank of Baroda NEFT/RTGS', () {
      final form = _itemById('neft_rtgs_transfer');
      final resolved = BankFormTemplates.resolve(form, {
        'Select Bank': 'Bank of Baroda',
      });
      expect(resolved, isNotNull);
      expect(resolved!.folder, 'bob_neft');
    });

    test('resolves State Bank of India and SBI alias to sbi_request', () {
      final form = _itemById('update_mobile_number');
      final resolvedSbi = BankFormTemplates.resolve(form, {
        'Select Bank': 'SBI',
      });
      final resolvedFull = BankFormTemplates.resolve(form, {
        'Select Bank': 'State Bank of India',
      });
      expect(resolvedSbi?.folder, 'sbi_request');
      expect(resolvedFull?.folder, 'sbi_request');
    });

    test('resolves HDFC Bank, ICICI Bank, Axis Bank, PNB, Canara, IDFC, Union', () {
      expect(
        BankFormTemplates.resolve(_itemById('neft_rtgs_transfer'), {
          'Select Bank': 'HDFC Bank',
        })?.folder,
        'hdfc_neft_rtgs',
      );
      expect(
        BankFormTemplates.resolve(_itemById('bank_savings_account'), {
          'Select Bank': 'HDFC Bank',
        })?.folder,
        'hdfc_account_open',
      );
      expect(
        BankFormTemplates.resolve(_itemById('deposit_cash'), {
          'Select Bank': 'ICICI Bank',
        })?.folder,
        'icici_cash_deposit_kn',
      );
      expect(
        BankFormTemplates.resolve(_itemById('neft_rtgs_transfer'), {
          'Select Bank': 'Axis Bank',
        })?.folder,
        'axis_transfer',
      );
      expect(
        BankFormTemplates.resolve(_itemById('update_mobile_number'), {
          'Select Bank': 'Punjab National Bank',
        })?.folder,
        'pnb_request',
      );
      expect(
        BankFormTemplates.resolve(_itemById('stop_cheque'), {
          'Select Bank': 'Canara Bank',
        })?.folder,
        'canara_request',
      );
      expect(
        BankFormTemplates.resolve(_itemById('open_fixed_deposit'), {
          'Select Bank': 'IDFC FIRST Bank',
        })?.folder,
        'idfc_fd',
      );
      expect(
        BankFormTemplates.resolve(_itemById('open_fixed_deposit'), {
          'Select Bank': 'IDFC FIRST Bank',
          'IDFC deposit customer type': 'New to bank',
        })?.folder,
        'idfc_fd_new',
      );
      expect(
        BankFormTemplates.resolve(_itemById('update_mobile_number'), {
          'Select Bank': 'Union Bank of India',
        })?.folder,
        'union_service_req_kn',
      );
      // Verifies removed 1-slot duplicate does not shadow the 7-slot template.
      final canaraLocker = BankFormTemplates.resolve(
        _itemById('locker_request'),
        {'Select Bank': 'Canara Bank'},
      );
      expect(canaraLocker?.folder, 'canara_locker');
      expect(canaraLocker?.slots.length, greaterThanOrEqualTo(7));
    });
  });

  group('Checkbox and radio support in BankGuidedAdapter', () {
    test(
      'sectionGroups retains check/ and radio groups without duplicates',
      () {
        final hdfcNeft = BankFormTemplates.all.firstWhere(
          (t) => t.folder == 'hdfc_neft_rtgs',
        );
        final groups = BankGuidedAdapter.sectionGroups(hdfcNeft);
        final keys = groups
            .expand((g) => g)
            .map((s) => BankGuidedAdapter.canonicalKey(s.key))
            .toList();
        expect(keys, contains('check/Transfer type'));
        expect(keys.where((k) => k == 'check/Transfer type').length, 1);
        expect(
          BankGuidedAdapter.fieldOptionsFor(hdfcNeft, 'check/Transfer type'),
          containsAll(['RTGS', 'NEFT']),
        );

        final canaraSavings = BankFormTemplates.all.firstWhere(
          (t) => t.folder == 'canara',
        );
        final canaraGroups = BankGuidedAdapter.sectionGroups(canaraSavings);
        final canaraKeys = canaraGroups
            .expand((g) => g)
            .map((s) => BankGuidedAdapter.canonicalKey(s.key))
            .toSet();
        expect(canaraKeys, containsAll(['gender', 'marital']));
        expect(
          BankGuidedAdapter.fieldOptionsFor(canaraSavings, 'gender'),
          containsAll(['Male', 'Female', 'Transgender']),
        );
      },
    );

    test('sectionBounds spans all checkboxes in a group on the same page', () {
      final hdfcNeft = BankFormTemplates.all.firstWhere(
        (t) => t.folder == 'hdfc_neft_rtgs',
      );
      final group = BankGuidedAdapter.sectionGroups(hdfcNeft).firstWhere(
        (g) => g.any(
          (s) => BankGuidedAdapter.canonicalKey(s.key) == 'check/Transfer type',
        ),
      );
      final bounds = BankGuidedAdapter.sectionBounds(hdfcNeft, group);
      final rtgs = hdfcNeft.slots
          .firstWhere((s) => s.key == 'check/Transfer type=RTGS')
          .normalized(hdfcNeft);
      final neft = hdfcNeft.slots
          .firstWhere((s) => s.key == 'check/Transfer type=NEFT')
          .normalized(hdfcNeft);
      expect(bounds.left, lessThanOrEqualTo(rtgs.left + 1e-6));
      expect(bounds.right, greaterThanOrEqualTo(neft.right - 1e-6));
    });

    test(
      'preserves full Bank and branch metadata and checkbox choices on export',
      () {
        final idfcTransfer = BankFormTemplates.all.firstWhere(
          (t) => t.folder == 'idfc_transfer',
        );
        final answers = BankGuidedAdapter.buildAnswersForExport(idfcTransfer, {
          'Bank and branch':
              'Bank: IDFC FIRST Bank\nBranch: Indiranagar\nIFSC: IDFB0080101',
          'branch': 'Indiranagar',
          'check/Transfer type': 'NEFT',
          'check/Beneficiary account type': 'Savings',
        });
        expect(answers['Bank and branch'], contains('IFSC: IDFB0080101'));
        expect(idfcTransfer.valueFor('check/Transfer type=NEFT', answers), 'X');
        expect(idfcTransfer.valueFor('check/Transfer type=RTGS', answers), '');
        expect(
          idfcTransfer.valueFor(
            'check/Beneficiary account type=Savings',
            answers,
          ),
          'X',
        );
        expect(
          idfcTransfer.valueFor(
            'check/Beneficiary account type=Current',
            answers,
          ),
          '',
        );
      },
    );

    test('multi-page templates map steps across multiple pages', () {
      final sbi = BankFormTemplates.all.firstWhere((t) => t.folder == 'sbi');
      final guided = BankGuidedAdapter.toGuidedTemplate(sbi);
      expect(guided.stepPages.values.toSet().length, greaterThan(1));

      final hdfcOpen = BankFormTemplates.all.firstWhere(
        (t) => t.folder == 'hdfc_account_open',
      );
      final hdfcGuided = BankGuidedAdapter.toGuidedTemplate(hdfcOpen);
      expect(hdfcGuided.stepPages.values.toSet().length, greaterThan(1));
    });

    test('resolves and exports all 5 newly mapped official forms', () async {
      final newCases = <({String bank, String formId, String folder})>[
        (bank: 'Canara Bank', formId: 'deposit_cash', folder: 'canara_deposit'),
        (
          bank: 'Canara Bank',
          formId: 'withdraw_cash',
          folder: 'canara_withdraw',
        ),
        (bank: 'Axis Bank', formId: 'apply_debit_card', folder: 'axis_debit'),
        (
          bank: 'HDFC Bank',
          formId: 'apply_personal_loan',
          folder: 'hdfc_personal_loan',
        ),
        (
          bank: 'Union Bank of India',
          formId: 'apply_personal_loan',
          folder: 'union_personal_loan_kn',
        ),
      ];
      for (final c in newCases) {
        final resolved = BankFormTemplates.resolve(_itemById(c.formId), {
          'Select Bank': c.bank,
        });
        expect(
          resolved?.folder,
          c.folder,
          reason: '${c.bank} / ${c.formId} should resolve to ${c.folder}',
        );
        final bytes = await PdfExportService.buildDraftPdf(
          form: _itemById(c.formId),
          answers: {
            'Bank and branch': 'Bank: ${c.bank}\nBranch: Bengaluru Main',
            'Full name': 'Asha Rao',
            'Account number': '123456789012',
            'Card request': 'New Card',
            'Loan type': 'Personal',
            'Interest rate type': 'Floating',
          },
          language: 'en',
        );
        expect(bytes.length, greaterThan(5000));
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      }
    });
  });

  group('BankGuidedAdapter and PDF export', () {
    test('SBI guided sections map entered values to the bank form', () {
      final bank = BankFormTemplates.all.firstWhere((t) => t.folder == 'sbi');
      final guided = BankGuidedAdapter.toGuidedTemplate(bank);
      expect(guided.template.steps.length, 7);
      expect(guided.stepPages['sbi-section-6'], 1);
      final answers = BankGuidedAdapter.buildAnswersForExport(bank, {
        'branch': 'Jayanagar',
        'field/Branch code': '12345',
        'field/Application date': '24/12/2026',
        'name': 'Asha Rao',
        'pan': 'ABCDE1234F',
        'address': 'Bengaluru',
      });
      expect(bank.valueFor('branch', answers), 'Jayanagar');
      expect(bank.valueFor('field/Branch code', answers), '12345');
      expect(bank.valueFor('name', answers), 'Asha Rao');
      expect(bank.valueFor('pan', answers), 'ABCDE1234F');
      expect(bank.valueFor('address', answers), 'Bengaluru');
    });
    test(
      'exports mapped Kannada supplementary card and Canara loan drafts',
      () async {
        final cases = <({String bank, String id, String field, int page})>[
          (
            bank: 'ICICI Bank',
            id: 'request_supplementary_credit_card_kn',
            field: 'field/Applicant full name',
            page: 1,
          ),
          (
            bank: 'Canara Bank',
            id: 'apply_personal_loan',
            field: 'field/Annual gross income',
            page: 2,
          ),
        ];
        for (final item in cases) {
          final form = _itemById(item.id);
          final answers = <String, String>{
            'Select Bank': item.bank,
            'Applicant full name': 'Asha Rao',
            'Annual gross income': '600000',
          };
          final template = BankFormTemplates.resolve(form, answers)!;
          expect(
            template.slots.any(
              (s) => s.key == item.field && s.page == item.page,
            ),
            isTrue,
          );
          expect(template.valueFor(item.field, answers), isNotEmpty);
          final bytes = await PdfExportService.buildDraftPdf(
            form: form,
            answers: answers,
            language: 'en',
          );
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        }
      },
    );
    test('converts all BankFormTemplates into valid guided steps', () {
      for (final bt in BankFormTemplates.all) {
        final result = BankGuidedAdapter.toGuidedTemplate(bt);
        expect(
          result.template.steps,
          isNotEmpty,
          reason: '${bt.bank} ${bt.folder} should have guided steps',
        );
        for (final step in result.template.steps) {
          expect(step.normalizedRect.left, inInclusiveRange(0.0, 1.0));
          expect(step.normalizedRect.top, inInclusiveRange(0.0, 1.0));
          expect(step.normalizedRect.width, greaterThan(0.0));
          expect(step.normalizedRect.height, greaterThan(0.0));
        }
      }
    });

    test('valueFor maps answers and leaves blank fields empty', () {
      final hdfcNeft = BankFormTemplates.all.firstWhere(
        (t) => t.folder == 'hdfc_neft_rtgs',
      );
      final answers = {
        'Transfer type': 'NEFT',
        'Applicant full name': 'Ramesh Kumar',
        'Account number': '123456789012',
        'Transfer amount (INR)': '5000',
      };
      expect(hdfcNeft.valueFor('check/Transfer type=NEFT', answers), 'X');
      expect(hdfcNeft.valueFor('check/Transfer type=RTGS', answers), '');
      expect(
        hdfcNeft.valueFor('field/Applicant full name', answers),
        'Ramesh Kumar',
      );
      expect(hdfcNeft.valueFor('acct', answers), '123456789012');
    });

    test(
      'builds non-empty bank source PDF bytes for BoB, HDFC, and SBI',
      () async {
        final cases = <({String bank, String formId})>[
          (bank: 'Bank of Baroda', formId: 'neft_rtgs_transfer'),
          (bank: 'HDFC Bank', formId: 'neft_rtgs_transfer'),
          (bank: 'State Bank of India', formId: 'update_mobile_number'),
        ];
        for (final c in cases) {
          final form = _itemById(c.formId);
          final bytes = await PdfExportService.buildDraftPdf(
            form: form,
            answers: {
              'Select Bank': c.bank,
              'Applicant full name': 'Asha Rao',
              'Account number': '987654321001',
              'Mobile number': '9876543210',
              'Branch name': 'Bengaluru Main',
              'Transfer amount (INR)': '2500',
              'Transfer type': 'NEFT',
            },
            language: 'en',
          );
          expect(
            bytes.length,
            greaterThan(5000),
            reason: '${c.bank} ${c.formId} should generate a real PDF',
          );
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        }
      },
    );
  });
}
