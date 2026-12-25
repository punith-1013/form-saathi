import 'dart:ui';

import 'form_catalogue_model.dart';

part 'additional_bank_form_templates.dart';
part 'expanded_bank_form_templates.dart';
part 'scanned_bank_form_templates.dart';

/// A position on a bank's published form, in source image coordinates.
class BankFormSlot {
  const BankFormSlot(
    this.page,
    this.key,
    this.x,
    this.y,
    this.width,
    this.height,
  );
  final int page;
  final String key;
  final double x, y, width, height;
  bool get isMark =>
      key == 'regular' ||
      key == 'mark' ||
      key.startsWith('check/') ||
      key.contains(':');
  bool get preserveCase => key == 'email' || key == 'field/Email address';

  Rect normalized(BankFormTemplate template) => Rect.fromLTWH(
    x / template.imageWidth,
    y / template.imageHeight,
    width / template.imageWidth,
    height / template.imageHeight,
  );
}

class BankFormTemplate {
  const BankFormTemplate({
    required this.bank,
    required this.folder,
    required this.sourceUrl,
    required this.pages,
    required this.imageWidth,
    required this.imageHeight,
    this.firstPage = 1,
    this.padPages = false,
    this.formId = 'bank_savings_account',
    this.alsoFor = const [],
    this.sourcePages = const [],
    required this.slots,
  });
  final String bank, folder, sourceUrl, formId;
  final List<String> alsoFor;
  final int pages, firstPage;
  final double imageWidth, imageHeight;
  final bool padPages;
  final List<int> sourcePages;
  final List<BankFormSlot> slots;

  bool supports(String id) => formId == id || alsoFor.contains(id);

  String imagePath(int page) {
    final number = (sourcePages.isEmpty ? page + firstPage : sourcePages[page])
        .toString();
    return 'assets/bank_forms/pages/$folder/page-${padPages ? number.padLeft(2, '0') : number}.jpg';
  }

  /// Answers without a matching place on this particular source form.
  /// Keep them on a separate FormSaathi sheet when exporting.
  Map<String, String> unplacedAnswers(
    FormCatalogueItem form,
    Map<String, String> answers,
  ) {
    const labels = {
      'branch': 'Bank and branch',
      'name': 'Full name',
      'first': 'First name on bank form',
      'middle': 'Middle name on bank form',
      'last': 'Last name on bank form',
      'dob': 'Date of birth',
      'mobile': 'Mobile number',
      'email': 'Email address',
      'address': 'Current address',
      'pin': 'PIN code',
      'pan': 'PAN card number',
      'gender': 'Gender',
      'marital': 'Marital status',
      'parent': 'Parent or spouse name',
      'father': 'Father name',
      'mother': 'Mother name',
      'motherMaiden': 'Mother’s maiden name',
      'spouse': 'Spouse name',
      'fatherHusband': 'Father or husband name',
      'relation': 'Relationship for parent or spouse',
      'income': 'Annual income (INR)',
      'city': 'Residential city',
      'district': 'Residential district',
      'state': 'Residential state',
      'country': 'Country of residence',
      'nominee': 'Nominee full name',
      'regular': 'Account type requested',
      'account': 'Account type requested',
    };
    final placed = <String>{};
    for (final slot in slots) {
      if (valueFor(slot.key, answers).isNotEmpty) {
        final label =
            slot.key.startsWith('permanent/') ||
                slot.key.startsWith('correspondence/')
            ? 'New residential address'
            : slot.key.startsWith('check/')
            ? slot.key.substring(6).split('=').first
            : slot.key == 'leaves'
            ? 'Number of cheque leaves'
            : slot.key.startsWith('field/')
            ? slot.key.substring(6)
            : slot.key == 'holder'
            ? 'Account holder name'
            : slot.key == 'acct'
            ? form.fields
                  .firstWhere(
                    (f) =>
                        f.label == 'Account number to close' ||
                        f.label == 'Account number' ||
                        f.label == 'Your account number',
                    orElse: () =>
                        const FormFieldItem(label: '', help: '', hint: ''),
                  )
                  .label
            : labels[slot.key.split(':').first];
        if (label != null) placed.add(label);
        if (slot.key.startsWith('permanent/') ||
            slot.key.startsWith('correspondence/')) {
          placed.add('PIN code');
        }
      }
    }
    return {
      for (final field in form.fields)
        if (!placed.contains(field.label) &&
            !field.label.startsWith('Confirm ') &&
            (answers[field.label] ?? '').trim().isNotEmpty)
          field.label: answers[field.label]!.trim(),
    };
  }

  /// Resolve only explicit answers. Empty values leave the source form blank.
  String valueFor(String key, Map<String, String> answers) {
    String answer(String label) => (answers[label] ?? '').trim();
    final branch = answer('Bank and branch');
    String branchPart(String label) {
      final match = RegExp(
        '^$label:'
        r'\s*(.+)$',
        caseSensitive: false,
        multiLine: true,
      ).firstMatch(branch);
      return match?.group(1)?.trim() ?? '';
    }

    final name = answer('Full name');
    if (key.startsWith('field/')) {
      final label = key.substring(6);
      final mode = answer('Balance settlement mode');
      if (answer('Nomination action') == 'Cancel' &&
          (label.startsWith('Nominee ') ||
              label.startsWith('Guardian ') ||
              label == 'Nomination share (%)')) {
        return '';
      }
      if (label.startsWith('Guardian ') &&
          (int.tryParse(answer('Nominee age')) ?? 18) >= 18) {
        return '';
      }
      if (label.startsWith('Proceeds ') &&
          ((label == 'Proceeds IDFC account number' &&
                  answer('Proceeds destination') != 'IDFC FIRST Bank') ||
              (label != 'Proceeds IDFC account number' &&
                  answer('Proceeds destination') != 'Other bank'))) {
        return '';
      }
      if (label == 'PAN card number' &&
          answer('Deposit amount (INR)').isNotEmpty &&
          templateDepositBelowPanThreshold(answers)) {
        return '';
      }
      if (label == 'Settlement account holder name' ||
          label == 'Settlement account type' ||
          label == 'Settlement branch/city') {
        if (mode != 'Transfer to another bank') return '';
      }
      if (label == 'IDFC settlement account number' ||
          label == 'Settlement city') {
        if (mode != 'Transfer to IDFC FIRST Bank') return '';
      }
      if ([
            'Settlement bank name',
            'Settlement IFSC code',
            'Confirm settlement account number',
          ].contains(label) &&
          mode != 'Transfer to another bank') {
        return '';
      }
      if (label == 'Settlement account number' &&
          mode != 'Transfer to another bank' &&
          !mode.startsWith('Transfer to another bank account')) {
        return '';
      }
      if (label == 'Axis settlement account number' &&
          mode != 'Transfer to Axis Bank') {
        return '';
      }
      final direct = answer(label);
      if (direct.isNotEmpty) return direct;
      if (label == 'Applicant full name') {
        for (final alt in [
          'Full name',
          'Account holder name',
          'Your full name',
          'Cardholder full name',
        ]) {
          if (answer(alt).isNotEmpty) return answer(alt);
        }
      }
      return '';
    }
    if (key.startsWith('check/')) {
      final parts = key.substring(6).split('=');
      return parts.length == 2 && answer(parts[0]) == parts[1] ? 'X' : '';
    }
    if (key.startsWith('permanent/') || key.startsWith('correspondence/')) {
      final parts = key.split('/');
      final type = answer('Address type');
      final selected =
          type == 'Both' ||
          (parts.first == 'permanent' && type == 'Permanent') ||
          (parts.first == 'correspondence' && type == 'Correspondence');
      if (!selected) return '';
      final address = answer('New residential address');
      final pin = answer('PIN code');
      final text = [
        address,
        if (pin.isNotEmpty && !address.contains(pin)) pin,
      ].where((part) => part.isNotEmpty).join(', ');
      final lines = <String>[];
      var line = '';
      for (final word in text.split(RegExp(r'\s+'))) {
        if (line.isNotEmpty &&
            line.length + word.length + 1 > 38 &&
            lines.length < 2) {
          lines.add(line);
          line = '';
        }
        line = line.isEmpty ? word : '$line $word';
      }
      lines.add(line);
      final index = (int.tryParse(parts.last) ?? 0) - 1;
      return index >= 0 && index < lines.length ? lines[index] : '';
    }
    if (key == 'mark') return 'X';
    if (key == 'amountWords') {
      final amount = [
        'Deposit amount (INR)',
        'Withdrawal amount (INR)',
        'Transfer amount (INR)',
        'Mandate amount (INR)',
      ].map(answer).firstWhere((value) => value.isNotEmpty, orElse: () => '');
      return _rupeesInWords(amount);
    }
    if (key == 'leaves') {
      return answer('Number of cheque leaves').split(' ').first;
    }
    if (key == 'bank') return branchPart('Bank');
    if (key == 'ifsc') return branchPart('IFSC');
    if (key == 'holder') {
      for (final label in [
        'Account holder name',
        'Full name',
        'Applicant full name',
        'Your full name',
      ]) {
        if (answer(label).isNotEmpty) return answer(label);
      }
      return '';
    }
    if (key == 'acct') {
      for (final label in [
        'Account number',
        'Account number to close',
        'Your account number',
        'Debit account number',
        'Deposit number',
        'Loan account number',
        'Closed account number',
      ]) {
        if (answer(label).isNotEmpty) return answer(label);
      }
      return '';
    }
    if (key.contains(':')) {
      final pair = key.split(':');
      final actual = valueFor(pair.first, answers).toLowerCase();
      return actual == pair.last.toLowerCase() ? 'X' : '';
    }
    switch (key) {
      case 'branch':
        return branchPart('Branch').isNotEmpty
            ? branchPart('Branch')
            : answer('Branch name');
      case 'name':
        if (name.isNotEmpty) return name;
        for (final alt in [
          'Applicant full name',
          'Account holder name',
          'Your full name',
        ]) {
          if (answer(alt).isNotEmpty) return answer(alt);
        }
        return '';
      case 'first':
        return answer('First name on bank form');
      case 'middle':
        return answer('Middle name on bank form');
      case 'last':
        return answer('Last name on bank form');
      case 'dob':
        return answer('Date of birth').replaceAll(RegExp(r'[/\-]'), '');
      case 'mobile':
        for (final alt in [
          'Mobile number',
          'New mobile number',
          'Depositor contact number',
        ]) {
          if (answer(alt).isNotEmpty) return answer(alt);
        }
        return '';
      case 'email':
        return answer('Email address');
      case 'address':
        for (final alt in [
          'Current address',
          'New residential address',
          'Residential address',
          'Business address',
        ]) {
          if (answer(alt).isNotEmpty) return answer(alt);
        }
        return '';
      case 'pin':
        return answer('PIN code');
      case 'pan':
        return answer('PAN card number');
      case 'gender':
        return answer('Gender');
      case 'marital':
        return answer('Marital status');
      case 'parent':
        return answer('Parent or spouse name');
      case 'father':
        return answer('Father name');
      case 'mother':
        return answer('Mother name');
      case 'motherMaiden':
        return answer('Mother’s maiden name');
      case 'spouse':
        return answer('Spouse name');
      case 'fatherHusband':
        return answer('Father or husband name');
      case 'relation':
        return answer('Relationship for parent or spouse');
      case 'regular':
        return (answer('Account type requested').isEmpty ||
                answer('Account type requested') == 'Regular savings account')
            ? 'X'
            : '';
      case 'income':
        return answer('Annual income (INR)');
      case 'city':
        return answer('Residential city');
      case 'district':
        return answer('Residential district');
      case 'state':
        return answer('Residential state');
      case 'country':
        return answer('Country of residence');
      case 'nominee':
        return answer('Nominee full name');
      case 'account':
        return (answer('Account type requested').isEmpty ||
                answer('Account type requested') == 'Regular savings account')
            ? 'Savings Fund Account'
            : '';
      default:
        return '';
    }
  }

  static bool templateDepositBelowPanThreshold(Map<String, String> answers) =>
      (int.tryParse(
            (answers['Deposit amount (INR)'] ?? '').replaceAll(',', ''),
          ) ??
          0) <
      50000;

  static String _rupeesInWords(String input) {
    final n = int.tryParse(input.replaceAll(',', ''));
    if (n == null || n < 0 || n > 999999999999) return '';
    const small = [
      'Zero',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen',
    ];
    const tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety',
    ];
    String words(int value) {
      if (value < 20) return small[value];
      if (value < 100) {
        return '${tens[value ~/ 10]} ${value % 10 == 0 ? '' : words(value % 10)}'
            .trim();
      }
      for (final unit in const [
        (10000000, 'Crore'),
        (100000, 'Lakh'),
        (1000, 'Thousand'),
        (100, 'Hundred'),
      ]) {
        if (value >= unit.$1) {
          final rest = value % unit.$1;
          return '${words(value ~/ unit.$1)} ${unit.$2} ${rest == 0 ? '' : words(rest)}'
              .trim();
        }
      }
      return '';
    }

    return words(n);
  }
}

/// Source forms are versioned locally. Add a template and its page images for
/// each verified bank and service. Never substitute another bank's form.
class BankFormTemplates {
  static const bobRequestUrl =
      'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/personal/you-can-see-below-links-also/revised-customer-request-form-10-18.pdf';
  static const axisClosureReasons = [
    'Deficiency in branch services',
    'Periodic charges on higher side',
    'Shifted to location without Axis Bank',
    'Periodic balance on higher side',
    'Dissatisfied with product offering',
    'Moving to foreign or private bank',
    'Moving to nationalised or co-operative bank',
    'Opening a different account scheme',
    'Deceased case, change in constitution or legal case',
    'Other relationships with the bank are closed',
  ];
  static const bobRequestHeader = <BankFormSlot>[
    BankFormSlot(0, 'bank', 66, 151, 182, 16),
    BankFormSlot(0, 'branch', 331, 151, 158, 16),
    BankFormSlot(0, 'holder', 151, 191, 516, 16),
    BankFormSlot(0, 'acct', 114, 229, 268, 16),
  ];
  static const bobRequestTemplates = <BankFormTemplate>[
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'update_address',
      folder: 'bob_request',
      sourcePages: [4],
      pages: 1,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [
        ...bobRequestHeader,
        BankFormSlot(0, 'mark', 31, 365, 14, 14),
        BankFormSlot(0, 'check/Address type=Permanent', 164, 365, 14, 14),
        BankFormSlot(0, 'check/Address type=Correspondence', 257, 365, 14, 14),
        BankFormSlot(0, 'check/Address type=Both', 380, 365, 14, 14),
        BankFormSlot(0, 'permanent/1', 120, 382, 230, 15),
        BankFormSlot(0, 'permanent/2', 120, 403, 230, 15),
        BankFormSlot(0, 'permanent/3', 120, 423, 230, 15),
        BankFormSlot(0, 'correspondence/1', 355, 382, 311, 15),
        BankFormSlot(0, 'correspondence/2', 355, 403, 311, 15),
        BankFormSlot(0, 'correspondence/3', 355, 423, 311, 15),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'update_email',
      folder: 'bob_request',
      sourcePages: [4],
      pages: 1,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [
        ...bobRequestHeader,
        BankFormSlot(0, 'mark', 31, 638, 14, 14),
        BankFormSlot(0, 'field/Email address', 104, 638, 563, 15),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'request_statement',
      folder: 'bob_request',
      sourcePages: [4, 5],
      pages: 2,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [
        ...bobRequestHeader,
        BankFormSlot(1, 'mark', 31, 307, 14, 14),
        BankFormSlot(1, 'field/Email address', 501, 307, 166, 15),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'activate_mobile_banking',
      folder: 'bob_request',
      sourcePages: [4, 5],
      pages: 2,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [...bobRequestHeader, BankFormSlot(1, 'mark', 31, 346, 14, 14)],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'activate_internet_banking',
      folder: 'bob_request',
      sourcePages: [4, 6],
      pages: 2,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [...bobRequestHeader, BankFormSlot(1, 'mark', 31, 177, 14, 14)],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'stop_cheque',
      folder: 'bob_request',
      sourcePages: [4, 5],
      pages: 2,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [
        ...bobRequestHeader,
        BankFormSlot(1, 'mark', 31, 831, 14, 14),
        BankFormSlot(1, 'field/Cheque number', 528, 851, 139, 15),
      ],
    ),
  ];
  static const all = <BankFormTemplate>[
    ...bobRequestTemplates,
    ...additionalBankFormTemplates,
    ...expandedBankFormTemplates,
    ...scannedBankFormTemplates,
    BankFormTemplate(
      bank: 'IDFC FIRST Bank',
      formId: 'deposit_cash',
      folder: 'idfc_deposit',
      pages: 1,
      imageWidth: 1200,
      imageHeight: 600,
      sourceUrl: 'https://www.idfcfirst.bank.in/content/dam/IDFCFirstBank/form-center/account-services/Cash-Cheque-Deposit-Slip-V1.pdf',
      slots: [
        BankFormSlot(0, 'branch', 172, 173, 105, 15),
        BankFormSlot(0, 'branch', 533, 173, 132, 15),
        BankFormSlot(0, 'field/Account holder name', 108, 193, 315, 25),
        BankFormSlot(0, 'field/Account holder name', 476, 208, 394, 28),
        BankFormSlot(0, 'field/Account number', 241, 226, 178, 15),
        BankFormSlot(0, 'field/Account number', 882, 211, 176, 15),
        BankFormSlot(0, 'field/PAN card number', 739, 172, 130, 15),
        BankFormSlot(0, 'check/Account type=Savings', 210, 246, 10, 10),
        BankFormSlot(0, 'check/Account type=Current', 273, 246, 10, 10),
        BankFormSlot(0, 'check/Account type=Credit Card', 334, 246, 10, 10),
        BankFormSlot(0, 'check/Account type=Savings', 938, 230, 10, 10),
        BankFormSlot(0, 'check/Account type=Current', 988, 230, 10, 10),
        BankFormSlot(0, 'check/Account type=Credit Card', 1033, 230, 10, 10),
        BankFormSlot(0, 'field/Deposit amount (INR)', 1004, 407, 56, 15),
        BankFormSlot(0, 'amountWords', 210, 412, 126, 16),
        BankFormSlot(0, 'amountWords', 595, 411, 246, 16),
        BankFormSlot(0, 'field/Depositor contact number', 957, 421, 134, 15),
      ],
    ),
    BankFormTemplate(
      bank: 'IDFC FIRST Bank',
      formId: 'withdraw_cash',
      folder: 'idfc_withdraw',
      pages: 1,
      imageWidth: 1200,
      imageHeight: 762,
      sourceUrl: 'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-services/Cash-Withdrawal-Slip.pdf',
      slots: [
        BankFormSlot(0, 'field/Account number', 318, 243, 269, 26),
        BankFormSlot(0, 'branch', 318, 287, 418, 26),
        BankFormSlot(0, 'field/Account holder name', 318, 341, 783, 26),
        BankFormSlot(0, 'amountWords', 318, 424, 783, 25),
        BankFormSlot(0, 'field/Withdrawal amount (INR)', 860, 465, 240, 26),
      ],
    ),
    BankFormTemplate(
      bank: 'Axis Bank',
      formId: 'close_bank_account',
      folder: 'axis_closure',
      pages: 1,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: 'https://www.axisbank.com/docs/default-source/download-document/personal/accounts/casa-closure-form.pdf',
      slots: [
        BankFormSlot(0, 'acct', 111, 79, 227, 15),
        BankFormSlot(0, 'field/First name on bank form', 168, 109, 163, 17),
        BankFormSlot(0, 'field/Middle name on bank form', 337, 109, 163, 17),
        BankFormSlot(0, 'field/Last name on bank form', 505, 109, 170, 17),
        BankFormSlot(
          0,
          'check/Reason for closure=Deficiency in branch services',
          21,
          159,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Periodic charges on higher side',
          21,
          173,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Shifted to location without Axis Bank',
          21,
          188,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Periodic balance on higher side',
          21,
          202,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Dissatisfied with product offering',
          21,
          216,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Moving to foreign or private bank',
          397,
          159,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Moving to nationalised or co-operative bank',
          397,
          173,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Opening a different account scheme',
          397,
          188,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Deceased case, change in constitution or legal case',
          397,
          202,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Reason for closure=Other relationships with the bank are closed',
          397,
          216,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Balance settlement mode=Transfer to another bank',
          21,
          287,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Balance settlement mode=Transfer to Axis Bank',
          21,
          380,
          11,
          11,
        ),
        BankFormSlot(
          0,
          'check/Balance settlement mode=Demand draft',
          21,
          398,
          11,
          11,
        ),
        BankFormSlot(0, 'field/Settlement bank name', 200, 305, 475, 15),
        BankFormSlot(0, 'field/Settlement account number', 200, 323, 227, 15),
        BankFormSlot(0, 'field/Settlement IFSC code', 496, 323, 153, 15),
        BankFormSlot(
          0,
          'field/Confirm settlement account number',
          200,
          341,
          227,
          15,
        ),
        BankFormSlot(
          0,
          'field/Axis settlement account number',
          200,
          379,
          475,
          15,
        ),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'neft_rtgs_transfer',
      folder: 'bob_neft',
      firstPage: 2,
      pages: 1,
      imageWidth: 990,
      imageHeight: 765,
      sourceUrl: 'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/05-25/rtgs-neft-paying-slip-05-11.pdf',
      slots: [
        BankFormSlot(0, 'branch', 85, 74, 140, 14),
        BankFormSlot(0, 'field/Your account number', 440, 192, 454, 15),
        BankFormSlot(0, 'field/Your full name', 474, 208, 425, 15),
        BankFormSlot(0, 'field/Transfer type', 365, 223, 533, 14),
        BankFormSlot(0, 'field/Beneficiary full name', 490, 238, 407, 26),
        BankFormSlot(0, 'field/Beneficiary bank name', 448, 266, 451, 15),
        BankFormSlot(0, 'field/Beneficiary branch name', 452, 282, 446, 15),
        BankFormSlot(0, 'field/Beneficiary IFSC code', 466, 297, 433, 16),
        BankFormSlot(0, 'field/Beneficiary account number', 429, 315, 471, 23),
        BankFormSlot(0, 'field/Beneficiary account type', 540, 338, 358, 21),
        BankFormSlot(0, 'field/Transfer amount (INR)', 360, 382, 538, 21),
        BankFormSlot(0, 'field/Beneficiary account number', 429, 471, 471, 25),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'apply_debit_card',
      folder: 'bob_debit',
      pages: 1,
      imageWidth: 733,
      imageHeight: 990,
      sourceUrl: 'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/pdfs2/2025/25-09/revised-debit-card-application-form-a4-eng-06-23.pdf',
      slots: [
        BankFormSlot(0, 'branch', 484, 139, 122, 15),
        BankFormSlot(0, 'field/Account number', 378, 155, 134, 15),
        BankFormSlot(0, 'field/Applicant full name', 130, 173, 309, 15),
        BankFormSlot(0, 'field/Name on card', 199, 257, 325, 15),
        BankFormSlot(0, 'field/Date of birth', 141, 231, 118, 15),
        BankFormSlot(0, 'check/Gender=Male', 398, 224, 13, 13),
        BankFormSlot(0, 'check/Gender=Female', 446, 224, 13, 13),
        BankFormSlot(0, 'check/Gender=Others', 508, 224, 13, 13),
        BankFormSlot(0, 'field/Mobile number', 154, 462, 123, 15),
        BankFormSlot(0, 'field/Email address', 362, 462, 280, 15),
        BankFormSlot(0, 'check/Card request=New', 99, 187, 13, 13),
        BankFormSlot(0, 'check/Card request=Re-issuance', 166, 187, 13, 13),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'close_bank_account',
      folder: 'bob_request',
      sourcePages: [4, 5],
      pages: 2,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [
        ...bobRequestHeader,
        BankFormSlot(1, 'mark', 31, 156, 14, 14),
        BankFormSlot(1, 'field/Settlement account number', 535, 158, 132, 15),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      formId: 'request_cheque_book',
      folder: 'bob_request',
      sourcePages: [4, 5],
      pages: 2,
      imageWidth: 701,
      imageHeight: 990,
      sourceUrl: bobRequestUrl,
      slots: [
        ...bobRequestHeader,
        BankFormSlot(1, 'mark', 31, 714, 14, 14),
        BankFormSlot(1, 'leaves', 372, 714, 67, 14),
        BankFormSlot(1, 'holder', 125, 735, 542, 15),
      ],
    ),
    BankFormTemplate(
      bank: 'Canara Bank',
      folder: 'canara',
      pages: 10,
      padPages: true,
      imageWidth: 990,
      imageHeight: 1400,
      sourceUrl: 'https://www.canarabank.bank.in/documents/d/guest/NF-1018-%20Account%20Opening%20Form%20For%20Resident%20Individual%28English%29-1',
      slots: [
        BankFormSlot(0, 'branch', 147, 216, 337, 22),
        BankFormSlot(0, 'regular', 168, 335, 22, 22),
        BankFormSlot(0, 'name', 252, 384, 671, 23),
        BankFormSlot(0, 'dob', 147, 461, 156, 21),
        BankFormSlot(0, 'gender:Male', 373, 460, 20, 22),
        BankFormSlot(0, 'gender:Female', 427, 460, 20, 22),
        BankFormSlot(0, 'gender:Transgender', 500, 460, 20, 22),
        BankFormSlot(0, 'marital:Married', 142, 491, 20, 21),
        BankFormSlot(0, 'marital:Unmarried', 217, 491, 20, 21),
        BankFormSlot(0, 'marital:Single', 312, 491, 20, 21),
        BankFormSlot(0, 'marital:Divorced', 383, 491, 20, 21),
        BankFormSlot(0, 'father', 252, 516, 671, 22),
        BankFormSlot(0, 'mother', 252, 550, 671, 22),
        BankFormSlot(0, 'spouse', 252, 579, 671, 22),
        BankFormSlot(0, 'income', 188, 803, 222, 22),
        BankFormSlot(0, 'pan', 92, 1054, 180, 22),
        BankFormSlot(0, 'mobile', 129, 1109, 264, 20),
        BankFormSlot(1, 'address', 162, 140, 759, 44),
        BankFormSlot(1, 'city', 162, 193, 260, 20),
        BankFormSlot(1, 'district', 519, 193, 402, 20),
        BankFormSlot(1, 'state', 162, 217, 260, 21),
        BankFormSlot(1, 'pin', 466, 217, 132, 21),
        BankFormSlot(1, 'country', 661, 217, 260, 21),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Baroda',
      folder: 'bob',
      firstPage: 11,
      padPages: true,
      pages: 10,
      imageWidth: 990,
      imageHeight: 1400,
      sourceUrl: 'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/personal/aof-individual-hindi-english-combined-02-16.pdf',
      slots: [
        BankFormSlot(0, 'branch', 125, 117, 383, 22),
        BankFormSlot(0, 'regular', 125, 244, 22, 22),
        BankFormSlot(0, 'name', 233, 333, 722, 23),
        BankFormSlot(0, 'dob', 125, 404, 170, 22),
        BankFormSlot(0, 'gender:Male', 362, 405, 22, 22),
        BankFormSlot(0, 'gender:Female', 420, 405, 22, 22),
        BankFormSlot(0, 'gender:Transgender', 489, 405, 22, 22),
        BankFormSlot(0, 'marital:Married', 686, 405, 22, 22),
        BankFormSlot(0, 'marital:Unmarried', 758, 405, 22, 22),
        BankFormSlot(0, 'marital:Single', 686, 425, 22, 22),
        BankFormSlot(0, 'marital:Divorced', 758, 425, 22, 22),
        BankFormSlot(0, 'parent', 233, 457, 722, 22),
        BankFormSlot(0, 'relation:Father', 29, 432, 22, 22),
        BankFormSlot(0, 'relation:Mother', 101, 432, 22, 22),
        BankFormSlot(0, 'relation:Spouse', 186, 432, 22, 22),
        BankFormSlot(0, 'income', 172, 794, 255, 22),
        BankFormSlot(0, 'pan', 59, 1028, 214, 22),
        BankFormSlot(0, 'mobile', 101, 1087, 290, 22),
        BankFormSlot(0, 'email', 466, 1087, 489, 22),
        BankFormSlot(1, 'address', 125, 130, 828, 53),
        BankFormSlot(1, 'city', 125, 196, 298, 22),
        BankFormSlot(1, 'district', 507, 196, 446, 22),
        BankFormSlot(1, 'state', 125, 231, 298, 22),
        BankFormSlot(1, 'pin', 507, 231, 170, 22),
      ],
    ),
    BankFormTemplate(
      bank: 'State Bank of India',
      folder: 'sbi',
      pages: 9,
      imageWidth: 990,
      imageHeight: 1400,
      sourceUrl: 'https://sbi.co.in/documents/16012/1557541/121120-Account%2BOpening%2BForm%2Bfor%2BIndividuals.pdf/',
      slots: [
        BankFormSlot(0, 'branch', 114, 190, 384, 21),
        BankFormSlot(0, 'field/Branch code', 592, 190, 128, 21),
        BankFormSlot(0, 'field/Application date', 738, 149, 170, 21),
        BankFormSlot(0, 'regular', 114, 307, 22, 22),
        BankFormSlot(0, 'name', 118, 373, 829, 22),
        BankFormSlot(0, 'dob', 118, 463, 172, 21),
        BankFormSlot(0, 'gender:Male', 353, 462, 20, 22),
        BankFormSlot(0, 'gender:Female', 418, 462, 20, 22),
        BankFormSlot(0, 'gender:Transgender', 490, 462, 20, 22),
        BankFormSlot(0, 'marital:Married', 118, 490, 20, 20),
        BankFormSlot(0, 'marital:Unmarried', 198, 490, 20, 20),
        BankFormSlot(0, 'marital:Single', 281, 490, 20, 20),
        BankFormSlot(0, 'marital:Divorced', 375, 490, 20, 20),
        BankFormSlot(0, 'parent', 118, 546, 807, 22),
        BankFormSlot(0, 'relation:Father', 118, 518, 20, 22),
        BankFormSlot(0, 'relation:Mother', 183, 518, 20, 22),
        BankFormSlot(0, 'relation:Spouse', 250, 518, 20, 22),
        BankFormSlot(0, 'income', 174, 927, 340, 22),
        BankFormSlot(0, 'pan', 116, 1027, 180, 22),
        BankFormSlot(0, 'mobile', 89, 1277, 305, 22),
        BankFormSlot(0, 'email', 438, 1277, 509, 22),
        BankFormSlot(1, 'address', 98, 320, 850, 54),
        BankFormSlot(1, 'city', 119, 382, 276, 22),
        BankFormSlot(1, 'district', 459, 382, 489, 22),
        BankFormSlot(1, 'state', 119, 414, 276, 22),
        BankFormSlot(1, 'pin', 438, 414, 128, 22),
        BankFormSlot(1, 'country', 671, 414, 277, 22),
      ],
    ),
    BankFormTemplate(
      bank: 'Axis Bank',
      folder: 'axis',
      pages: 14,
      padPages: true,
      imageWidth: 990,
      imageHeight: 1400,
      sourceUrl: 'https://www.axisbank.com/docs/default-source/business-banking/savings-current-account-opening-form.pdf',
      slots: [
        BankFormSlot(0, 'name', 192, 306, 765, 24),
        BankFormSlot(0, 'regular', 77, 159, 15, 15),
        BankFormSlot(0, 'dob', 144, 470, 166, 22),
        BankFormSlot(0, 'pan', 94, 511, 216, 22),
        BankFormSlot(0, 'father', 720, 511, 235, 22),
        BankFormSlot(0, 'motherMaiden', 170, 540, 358, 22),
        BankFormSlot(0, 'address', 205, 591, 750, 55),
        BankFormSlot(0, 'city', 646, 657, 311, 22),
        BankFormSlot(0, 'pin', 141, 680, 80, 22),
        BankFormSlot(0, 'state', 280, 680, 352, 22),
        BankFormSlot(0, 'mobile', 100, 750, 172, 22),
        BankFormSlot(0, 'email', 450, 750, 507, 22),
      ],
    ),
    BankFormTemplate(
      bank: 'Punjab National Bank',
      folder: 'pnb',
      pages: 8,
      imageWidth: 1082,
      imageHeight: 1400,
      sourceUrl:
          'https://www.pnbindia.in/document/download-form/aof_revised.pdf',
      slots: [
        BankFormSlot(0, 'branch', 205, 162, 170, 20),
        BankFormSlot(0, 'first', 236, 1056, 750, 22),
        BankFormSlot(0, 'middle', 236, 1078, 750, 22),
        BankFormSlot(0, 'last', 236, 1100, 750, 22),
        BankFormSlot(0, 'account:Savings Fund Account', 338, 355, 37, 74),
        BankFormSlot(3, 'branch', 248, 290, 82, 20),
        BankFormSlot(3, 'name', 217, 226, 750, 20),
        BankFormSlot(3, 'address', 120, 258, 850, 20),
        BankFormSlot(3, 'nominee', 385, 410, 88, 22),
        BankFormSlot(4, 'branch', 510, 146, 138, 20),
        BankFormSlot(4, 'first', 236, 364, 750, 21),
        BankFormSlot(4, 'middle', 236, 385, 750, 21),
        BankFormSlot(4, 'last', 236, 406, 750, 21),
        BankFormSlot(4, 'fatherHusband', 264, 449, 706, 36),
        BankFormSlot(4, 'gender:Male', 365, 486, 27, 33),
        BankFormSlot(4, 'gender:Female', 510, 486, 23, 33),
        BankFormSlot(4, 'dob', 313, 519, 200, 33),
        BankFormSlot(4, 'address', 268, 708, 654, 50),
        BankFormSlot(4, 'city', 268, 758, 395, 18),
        BankFormSlot(4, 'pin', 697, 758, 225, 18),
        BankFormSlot(4, 'email', 160, 792, 309, 18),
        BankFormSlot(4, 'mobile', 567, 792, 355, 18),
      ],
    ),
    BankFormTemplate(
      bank: 'Bank of Maharashtra',
      folder: 'bom',
      pages: 6,
      imageWidth: 990,
      imageHeight: 1400,
      sourceUrl: 'https://bankofmaharashtra.bank.in/writereaddata/documentlibrary/06d12e0a-8814-49fe-ba14-c64233990720.pdf',
      slots: [
        BankFormSlot(0, 'branch', 187, 184, 343, 22),
        BankFormSlot(0, 'regular', 187, 331, 22, 22),
        BankFormSlot(0, 'name', 269, 427, 662, 21),
        BankFormSlot(0, 'dob', 188, 485, 156, 20),
        BankFormSlot(0, 'gender:Male', 409, 484, 20, 22),
        BankFormSlot(0, 'gender:Female', 478, 484, 20, 22),
        BankFormSlot(0, 'gender:Transgender', 530, 484, 20, 22),
        BankFormSlot(0, 'marital:Married', 188, 513, 20, 22),
        BankFormSlot(0, 'marital:Unmarried', 269, 513, 20, 22),
        BankFormSlot(0, 'marital:Single', 360, 513, 20, 22),
        BankFormSlot(0, 'parent', 269, 573, 662, 21),
        BankFormSlot(0, 'relation:Father', 187, 543, 22, 22),
        BankFormSlot(0, 'relation:Mother', 269, 543, 22, 22),
        BankFormSlot(0, 'relation:Spouse', 347, 543, 22, 22),
        BankFormSlot(0, 'income', 188, 845, 302, 21),
        BankFormSlot(0, 'pan', 408, 1175, 202, 22),
        BankFormSlot(0, 'mobile', 187, 1248, 303, 22),
        BankFormSlot(0, 'email', 550, 1248, 382, 22),
        BankFormSlot(1, 'address', 188, 400, 744, 22),
        BankFormSlot(1, 'city', 188, 430, 277, 22),
        BankFormSlot(1, 'district', 529, 430, 403, 22),
        BankFormSlot(1, 'state', 188, 461, 340, 22),
        BankFormSlot(1, 'pin', 804, 461, 128, 22),
      ],
    ),
  ];

  static String _normalizeBankName(String raw) {
    final lower = raw.trim().toLowerCase();
    return switch (lower) {
      'sbi' || 'state bank of india' => 'state bank of india',
      'bob' || 'bank of baroda' => 'bank of baroda',
      'pnb' || 'punjab national bank' => 'punjab national bank',
      'bom' || 'bank of maharashtra' => 'bank of maharashtra',
      'union bank' || 'union bank of india' => 'union bank of india',
      _ => lower,
    };
  }

  static BankFormTemplate? resolve(
    FormCatalogueItem form,
    Map<String, String> answers,
  ) {
    final value = answers['Bank and branch'] ?? '';
    final match = RegExp(
      r'^Bank:\s*(.+)$',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(value);
    final rawBank = (match?.group(1) ?? answers['Select Bank'] ?? '').trim();
    final bank = _normalizeBankName(rawBank);
    if (bank.isEmpty) return null;

    if (bank == 'idfc first bank' &&
        form.id == 'open_fixed_deposit' &&
        answers['IDFC deposit customer type'] == 'New to bank') {
      for (final template in all) {
        if (template.folder == 'idfc_fd_new') return template;
      }
    }

    // Prefer exact formId matches over generic `alsoFor` multi-service forms.
    for (final template in all) {
      if (template.formId == form.id &&
          _normalizeBankName(template.bank) == bank) {
        return template;
      }
    }
    for (final template in all) {
      if (template.alsoFor.contains(form.id) &&
          _normalizeBankName(template.bank) == bank) {
        return template;
      }
    }
    return null;
  }
}
