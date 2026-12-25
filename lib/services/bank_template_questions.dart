import 'package:flutter/services.dart';

import '../models/bank_form_template.dart';
import '../models/form_catalogue_model.dart';

/// Questions corresponding to mapped areas of the selected source form.
List<FormFieldItem> bankTemplateQuestions(
  BankFormTemplate template, [
  Map<String, String> answers = const {},
]) {
  if (template.formId != 'bank_savings_account') {
    final keys = template.slots.map((s) => s.key).toSet();
    final result = <FormFieldItem>[];
    void question(
      String label,
      String help, {
      List<String> options = const [],
      TextInputType keyboard = TextInputType.text,
      FormValidationType validation = FormValidationType.none,
      bool optional = false,
    }) {
      result.add(
        FormFieldItem(
          label: label,
          help: help,
          hint: label,
          options: options,
          keyboardType: keyboard,
          validationRules: [
            if (!optional)
              const FormValidationRule(type: FormValidationType.required),
            if (validation != FormValidationType.none)
              FormValidationRule(type: validation),
          ],
        ),
      );
    }

    if (keys.contains('holder')) {
      question(
        'Account holder name',
        'Enter the name recorded on the account.',
      );
    }
    if (keys.contains('check/Address type=Permanent')) {
      question(
        'Address type',
        'Choose which address you want to update.',
        options: ['Permanent', 'Correspondence', 'Both'],
      );
    }
    for (final part in ['First', 'Middle', 'Last']) {
      final label = '$part name on bank form';
      if (keys.contains('field/$label')) {
        question(
          label,
          'Enter this part of your name as recorded by the bank.',
          optional: part != 'First',
        );
      }
    }
    if (keys.contains('field/Email address') &&
        template.formId != 'apply_debit_card') {
      question(
        'Email address',
        'Enter the email address requested for this service.',
        keyboard: TextInputType.emailAddress,
        validation: FormValidationType.email,
      );
    }
    if (keys.contains('check/Account type=Savings')) {
      question(
        'Account type',
        'Choose the type of account receiving the deposit.',
        options: ['Savings', 'Current', 'Credit Card'],
      );
      if (!BankFormTemplate.templateDepositBelowPanThreshold(answers)) {
        question(
          'PAN card number',
          'Enter the PAN requested on this deposit slip.',
          validation: FormValidationType.pan,
        );
      }
    }
    if (keys.contains('field/Transfer type')) {
      question(
        'Transfer type',
        'Choose NEFT or RTGS as requested by the bank.',
        options: ['NEFT', 'RTGS'],
      );
      question('Beneficiary bank name', 'Enter the receiving bank name.');
      question('Beneficiary branch name', 'Enter the receiving branch name.');
      question(
        'Beneficiary account type',
        'Choose the account type confirmed by the recipient.',
        options: ['SB', 'CA', 'OD', 'CC', 'NRE', 'Credit Card'],
      );
    }
    if (keys.contains('check/Card request=New')) {
      question(
        'Card request',
        'Choose a new card or a replacement.',
        options: ['New', 'Re-issuance'],
      );
      question('Name on card', 'Enter the name you want printed on the card.');
      question(
        'Email address',
        'Enter your email if requested by the bank.',
        keyboard: TextInputType.emailAddress,
        validation: FormValidationType.email,
        optional: true,
      );
      question(
        'Mobile number',
        'Enter your registered mobile number.',
        keyboard: TextInputType.phone,
        validation: FormValidationType.phone,
      );
      question(
        'Date of birth',
        'Enter your date of birth as DD/MM/YYYY.',
        keyboard: TextInputType.datetime,
        validation: FormValidationType.dob,
      );
      question(
        'Gender',
        'Choose the option requested on the card form.',
        options: ['Male', 'Female', 'Others'],
        optional: true,
      );
    }
    if (keys.contains('check/Transfer type=NEFT')) {
      question(
        'Transfer type',
        'Choose NEFT or RTGS.',
        options: ['NEFT', 'RTGS'],
      );
      question('Beneficiary bank name', 'Enter the recipient’s bank.');
      question('Beneficiary branch name', 'Enter the recipient’s branch.');
      question(
        'Beneficiary account type',
        'Confirm the recipient’s account type.',
        options: ['Savings', 'Current'],
      );
    }
    if (keys.contains('field/Customer ID')) {
      question(
        'Customer ID',
        'Enter your IDFC FIRST customer ID.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
      );
    }
    if (keys.contains('field/Aadhaar number')) {
      question(
        'Aadhaar number',
        'Enter your 12-digit Aadhaar number.',
        keyboard: TextInputType.number,
        validation: FormValidationType.aadhaar,
        optional: true,
      );
    }
    if (keys.contains('field/Beneficiary full name')) {
      question(
        'Beneficiary full name',
        'Enter the full name of the person receiving the transfer.',
      );
    }
    if (keys.contains('field/Beneficiary account number')) {
      question(
        'Beneficiary account number',
        'Enter the recipient’s bank account number.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
      );
    }
    if (keys.contains('field/Confirm beneficiary account number')) {
      question(
        'Confirm beneficiary account number',
        'Re-enter the recipient’s bank account number to confirm.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
      );
    }
    if (keys.contains('field/Cheque number')) {
      question(
        'Cheque number',
        'Enter the 6-digit cheque number if paying or requesting by cheque.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
        optional: true,
      );
    }
    if (keys.contains('field/Deposit amount (INR)')) {
      question(
        'Deposit amount (INR)',
        'Enter the deposit amount in rupees.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
      );
    }
    if (keys.contains('field/Transfer amount (INR)')) {
      question(
        'Transfer amount (INR)',
        'Enter the transfer amount in rupees.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
      );
    }
    if (keys.contains('field/Transfer purpose or remarks')) {
      question(
        'Transfer purpose or remarks',
        'Enter a short purpose or remark for the transfer.',
        optional: true,
      );
    }
    if (keys.contains('field/Requested loan amount (INR)')) {
      question(
        'Requested loan amount (INR)',
        'Enter the loan or facility amount requested in rupees.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
      );
    }
    if (keys.contains('field/Reason for closure')) {
      question(
        'Reason for closure',
        'Enter the reason for closing or modifying the account.',
        optional: true,
      );
    }
    if (keys.contains('field/Locker size')) {
      question(
        'Locker size',
        'Choose the requested locker size.',
        options: ['Small', 'Medium', 'Large', 'Extra Large'],
      );
    }
    if (keys.contains('check/Debit type=Fixed amount')) {
      question(
        'Debit type',
        'Choose a fixed or maximum debit amount.',
        options: ['Fixed amount', 'Maximum amount'],
      );
    }
    if (keys.contains('field/Account holder name') &&
        !keys.contains('holder')) {
      question(
        'Account holder name',
        'Enter the name recorded on the account.',
      );
    }
    if (keys.contains('field/Applicant full name')) {
      question('Applicant full name', 'Enter the primary applicant’s name.');
    }
    if (keys.contains('field/Tenure years')) {
      for (final label in ['Tenure years', 'Tenure months', 'Tenure days']) {
        question(
          label,
          'Enter the duration in this unit. Enter 0 if unused.',
          keyboard: TextInputType.number,
          validation: FormValidationType.numberOnly,
        );
      }
      question(
        'Mode of operation',
        'Choose the account operation mode.',
        options: [
          'Singly',
          'Jointly',
          'Either or Survivor',
          'Former or Survivor',
        ],
      );
      question(
        'Maturity instruction',
        'Choose what should happen at maturity.',
        options: [
          'Renew Principal and Interest',
          'Renew Principal and Payout Interest',
          'Renew Principal',
          'Payout, Do not Renew',
        ],
      );
    }
    if (keys.contains('field/Cheque date')) {
      question(
        'Cheque date',
        'Enter the date on the cheque if known.',
        keyboard: TextInputType.datetime,
        validation: FormValidationType.dob,
        optional: true,
      );
      question(
        'Cheque amount (INR)',
        'Enter the cheque amount if known.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
        optional: true,
      );
      question('Payee name', 'Enter the payee if known.', optional: true);
    }
    if (keys.contains('field/Receiving account number')) {
      question(
        'Beneficiary name',
        'Enter the receiving account holder’s name.',
      );
      question(
        'Beneficiary IFSC code',
        'Enter the receiving branch IFSC.',
        validation: FormValidationType.ifsc,
      );
      question(
        'End date',
        'Enter the end date if applicable.',
        keyboard: TextInputType.datetime,
        validation: FormValidationType.dob,
        optional: true,
      );
    }
    if (keys.contains('field/Proceeds IDFC account number')) {
      question(
        'Proceeds destination',
        'Choose where to receive the deposit proceeds.',
        options: ['IDFC FIRST Bank', 'Other bank'],
      );
      final destination = answers['Proceeds destination'];
      if (destination == 'IDFC FIRST Bank') {
        question(
          'Proceeds IDFC account number',
          'Enter your IDFC FIRST account number.',
          keyboard: TextInputType.number,
          validation: FormValidationType.numberOnly,
        );
      } else if (destination == 'Other bank') {
        question(
          'Proceeds account number',
          'Enter the receiving account number.',
          keyboard: TextInputType.number,
          validation: FormValidationType.numberOnly,
        );
        question('Proceeds bank name', 'Enter the receiving bank.');
        question(
          'Proceeds account holder name',
          'Enter the receiving account holder’s name.',
        );
        question(
          'Proceeds account type',
          'Choose the receiving account type.',
          options: ['Savings', 'Current'],
        );
        question(
          'Proceeds IFSC code',
          'Enter the receiving branch IFSC.',
          validation: FormValidationType.ifsc,
        );
      }
    }
    if (keys.contains('field/Nature of deposit')) {
      question(
        'Nature of deposit',
        'Choose the type of deposit.',
        options: [
          'Savings account',
          'Current account',
          'Fixed deposit',
          'Recurring deposit',
        ],
      );
      if (answers['Nomination action'] == 'Add' ||
          answers['Nomination action'] == 'Change') {
        question('Nominee full name', 'Enter the first nominee’s full name.');
        question('Nominee address', 'Enter the nominee’s address.');
        question(
          'Nominee contact',
          'Enter email or mobile if available.',
          optional: true,
        );
        question(
          'Nominee relationship',
          'Enter the relationship if applicable.',
          optional: true,
        );
        question(
          'Nominee age',
          'Enter the nominee’s age in years.',
          keyboard: TextInputType.number,
          validation: FormValidationType.numberOnly,
        );
        question(
          'Nomination share (%)',
          'For a single deposit nominee enter 100. Leave blank for a locker.',
          keyboard: TextInputType.number,
          validation: FormValidationType.numberOnly,
          optional: true,
        );
        final age = int.tryParse(answers['Nominee age'] ?? '');
        if (age != null && age < 18) {
          question('Guardian name', 'Enter the guardian’s name.');
          question(
            'Guardian relationship',
            'Enter the guardian’s relationship to the nominee.',
          );
          question('Guardian address', 'Enter the guardian’s address.');
        }
      }
    }
    final mode = answers['Balance settlement mode'] ?? '';
    if (template.bank == 'IDFC FIRST Bank' &&
        template.formId == 'close_bank_account') {
      if (mode == 'Transfer to another bank') {
        question(
          'Settlement account holder name',
          'Enter your name on the receiving account.',
        );
        question(
          'Settlement account type',
          'Choose the receiving account type.',
          options: ['Savings', 'Current'],
        );
        question(
          'Settlement branch/city',
          'Enter the receiving branch or city.',
        );
      } else if (mode == 'Transfer to IDFC FIRST Bank') {
        question(
          'IDFC settlement account number',
          'Enter your other IDFC FIRST account number.',
          keyboard: TextInputType.number,
          validation: FormValidationType.numberOnly,
        );
        question('Settlement city', 'Enter the city of the receiving branch.');
      }
    }
    if (template.bank == 'Axis Bank' &&
        template.formId == 'close_bank_account') {
      if (mode == 'Transfer to another bank') {
        question(
          'Settlement bank name',
          'Enter the bank receiving the balance.',
        );
        question(
          'Settlement IFSC code',
          'Enter the receiving branch IFSC.',
          validation: FormValidationType.ifsc,
        );
      }
      if (mode == 'Transfer to Axis Bank') {
        question(
          'Axis settlement account number',
          'Enter the receiving Axis account.',
          keyboard: TextInputType.number,
          validation: FormValidationType.numberOnly,
        );
      }
    }
    if (keys.contains('field/Settlement account number') &&
        (mode == 'Transfer to another bank' ||
            mode.startsWith('Transfer to another bank account'))) {
      question(
        'Settlement account number',
        'Enter the account to receive the remaining balance.',
        keyboard: TextInputType.number,
        validation: FormValidationType.numberOnly,
      );
      if (template.bank == 'Axis Bank' || template.bank == 'IDFC FIRST Bank') {
        result.add(
          FormFieldItem(
            label: 'Confirm settlement account number',
            help: 'Enter the receiving account number again.',
            hint: 'Confirm account number',
            keyboardType: TextInputType.number,
            validationRules: [
              const FormValidationRule(type: FormValidationType.required),
              FormValidationRule(
                type: FormValidationType.crossField,
                errorMessageEn: 'The account numbers do not match.',
                customCheck: (value, answers) =>
                    value == answers['Settlement account number'],
              ),
            ],
          ),
        );
      }
    }
    // Scanned forms can contain additional fields unique to a bank.
    for (final key in keys.where((key) => key.startsWith('field/'))) {
      final label = key.substring(6);
      if (label == 'PAN card number' &&
          keys.contains('check/Account type=Savings') &&
          BankFormTemplate.templateDepositBelowPanThreshold(answers)) {
        continue;
      }
      if (answers['Nomination action'] == 'Cancel' &&
          (label.startsWith('Nominee ') ||
              label.startsWith('Guardian ') ||
              label == 'Nomination share (%)')) {
        continue;
      }
      if ([
            'Settlement bank name',
            'Settlement IFSC code',
            'Settlement account number',
            'Confirm settlement account number',
            'Settlement account holder name',
            'Settlement account type',
            'Settlement branch/city',
          ].contains(label) &&
          mode != 'Transfer to another bank' &&
          !mode.startsWith('Transfer to another bank account')) {
        continue;
      }
      if (label == 'Axis settlement account number' &&
          mode != 'Transfer to Axis Bank') {
        continue;
      }
      if (label.startsWith('Guardian ') &&
          (int.tryParse(answers['Nominee age'] ?? '') ?? 18) >= 18) {
        continue;
      }
      if (result.any((field) => field.label == label)) continue;
      question(
        label,
        'Enter the value requested in this field on the bank form.',
        optional: true,
      );
    }
    return result;
  }
  final keys = template.slots.map((slot) => slot.key.split(':').first).toSet();
  final fields = <FormFieldItem>[];
  void add(
    String key,
    String label,
    String help, {
    List<String> options = const [],
    bool required = false,
    TextInputType keyboard = TextInputType.text,
    FormValidationType validation = FormValidationType.none,
  }) {
    if (!keys.contains(key)) return;
    fields.add(
      FormFieldItem(
        label: label,
        help: help,
        hint: label,
        options: options,
        keyboardType: keyboard,
        validationRules: [
          if (required)
            const FormValidationRule(type: FormValidationType.required),
          if (validation != FormValidationType.none)
            FormValidationRule(type: validation),
        ],
      ),
    );
  }

  add(
    'first',
    'First name on bank form',
    'Enter your first name as shown on your ID.',
    required: true,
  );
  add(
    'middle',
    'Middle name on bank form',
    'Leave blank if you have no middle name.',
  );
  add(
    'last',
    'Last name on bank form',
    'Leave blank if you have no last name.',
  );
  add(
    'gender',
    'Gender',
    'Choose the option you want marked on the form.',
    options: ['Male', 'Female', 'Transgender', 'Prefer not to say'],
  );
  add(
    'marital',
    'Marital status',
    'Choose the option that applies to you.',
    options: [
      'Married',
      'Unmarried',
      'Single',
      'Divorced',
      'Prefer not to say',
    ],
  );
  add(
    'parent',
    'Parent or spouse name',
    'Enter the parent or spouse name requested by the bank.',
  );
  add('father', 'Father name', 'Enter your father’s name if requested.');
  add('mother', 'Mother name', 'Enter your mother’s name if requested.');
  add('spouse', 'Spouse name', 'Enter your spouse’s name if applicable.');
  add(
    'fatherHusband',
    'Father or husband name',
    'Enter the name requested on the form.',
  );
  add(
    'motherMaiden',
    'Mother’s maiden name',
    'Enter your mother’s maiden name if requested.',
  );
  add(
    'relation',
    'Relationship for parent or spouse',
    'Choose which relationship applies to the name entered.',
    options: ['Father', 'Mother', 'Spouse', 'Leave blank'],
  );
  add(
    'income',
    'Annual income (INR)',
    'Enter your annual income in rupees if applicable.',
    keyboard: TextInputType.number,
    validation: FormValidationType.numberOnly,
  );
  add(
    'email',
    'Email address',
    'Enter your email address if available.',
    keyboard: TextInputType.emailAddress,
    validation: FormValidationType.email,
  );
  add(
    'city',
    'Residential city',
    'Enter the city or town where you live.',
    required: true,
  );
  add(
    'district',
    'Residential district',
    'Enter your residential district.',
    required: true,
  );
  add(
    'state',
    'Residential state',
    'Enter your residential state.',
    required: true,
  );
  add(
    'country',
    'Country of residence',
    'Enter your country of residence.',
    required: true,
  );
  return fields;
}
