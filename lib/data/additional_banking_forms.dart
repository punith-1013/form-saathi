import 'package:material_ui/material_ui.dart';

import '../models/form_catalogue_model.dart';

/// Additional service guides. A published layout is used only when a matching
/// bank and service exists in BankFormTemplates.
List<FormCatalogueItem> additionalBankingForms(FormDocumentItem identity) {
  FormFieldItem text(String label, {bool optional = false}) => FormFieldItem(
    label: label,
    help: 'Enter the $label requested for this service.',
    hint: label,
    validationRules: [
      if (!optional)
        const FormValidationRule(type: FormValidationType.required),
    ],
  );
  FormFieldItem number(String label) => FormFieldItem(
    label: label,
    help: 'Enter the $label shown in your bank records.',
    hint: label,
    keyboardType: TextInputType.number,
    validationRules: const [
      FormValidationRule(type: FormValidationType.required),
      FormValidationRule(type: FormValidationType.numberOnly),
    ],
  );
  FormFieldItem choice(String label, List<String> options) => FormFieldItem(
    label: label,
    help: 'Choose the option that applies.',
    hint: label,
    options: options,
  );
  FormFieldItem email() => const FormFieldItem(
    label: 'Email address',
    help: 'Enter the email address for this request.',
    hint: 'Email address',
    keyboardType: TextInputType.emailAddress,
    validationRules: [
      FormValidationRule(type: FormValidationType.required),
      FormValidationRule(type: FormValidationType.email),
    ],
  );
  FormCatalogueItem service(
    String id,
    String title,
    List<FormFieldItem> fields, {
    IconData icon = Icons.account_balance_rounded,
    List<FormDocumentItem>? documents,
  }) => FormCatalogueItem(
    id: id,
    title: title,
    category: 'Banking',
    summary: 'Prepare a draft to $title. Confirm requirements with your bank.',
    icon: icon,
    fields: fields,
    documents: documents ?? [identity],
    officialSourceUrl: '',
    lastCheckedDate: '',
  );
  final account = number('Account number');
  final name = text('Applicant full name');
  final loanDocs = [
    identity,
    const FormDocumentItem(
      name: 'Income and purpose documents',
      original: 'Bring originals or bank-accepted digital records.',
      copy: 'Carry self-attested copies if requested.',
      note: 'Requirements depend on the loan and lender.',
    ),
  ];
  return [
    service('apply_debit_card', 'Request a debit card', [
      account,
      name,
    ], icon: Icons.credit_card_rounded),
    service('block_debit_card', 'Block a lost or stolen debit card', [
      account,
      text('Cardholder full name'),
      text('Reason for blocking'),
    ], icon: Icons.block_rounded),
    service('replace_credit_card', 'Replace a lost or damaged credit card', [
      text('Cardholder full name'),
      text('Last four digits of the card'),
      text('Reason for replacement'),
    ], icon: Icons.credit_card_rounded),
    service(
      'request_supplementary_credit_card',
      'Request a supplementary credit card',
      [text('Primary cardholder full name'), text('Supplementary cardholder full name')],
      icon: Icons.credit_card_rounded,
    ),
    service('update_email', 'Update registered email', [account, email()]),
    service('request_statement', 'Request an account statement', [
      account,
      email(),
    ]),
    service('stop_cheque', 'Stop a cheque payment', [
      account,
      number('Cheque number'),
    ]),
    service('activate_mobile_banking', 'Activate mobile banking', [account]),
    service('activate_internet_banking', 'Activate internet banking', [
      account,
    ]),
    service('update_kyc', 'Update KYC details', [
      account,
      choice('Document type', [
        'PAN',
        'Passport',
        'Driving licence',
        'Voter ID',
        'Other',
      ]),
      text('Document reference'),
    ]),
    service('update_nomination', 'Add, change or cancel nomination', [
      account,
      choice('Nomination action', ['Add', 'Change', 'Cancel']),
    ]),
    service('standing_instruction', 'Set a standing instruction', [
      account,
      number('Receiving account number'),
      number('Transfer amount (INR)'),
      choice('Frequency', ['Daily', 'Monthly', 'Quarterly', 'Yearly']),
      const FormFieldItem(
        label: 'Start date',
        help: 'Enter the first transfer date.',
        hint: 'DD/MM/YYYY',
        keyboardType: TextInputType.datetime,
        validationRules: [
          FormValidationRule(type: FormValidationType.required),
          FormValidationRule(type: FormValidationType.dob),
        ],
      ),
    ]),
    service('nach_mandate', 'Prepare a NACH mandate', [
      account,
      name,
      text('Payee or utility name'),
      number('Mandate amount (INR)'),
      choice('Debit frequency', [
        'As presented',
        'Daily',
        'Weekly',
        'Monthly',
        'Quarterly',
        'Yearly',
      ]),
    ]),
    service(
      'corporate_internet_banking',
      'Request corporate internet banking',
      [text('Organisation name'), account, name, email()],
    ),
    service('deposit_recurring', 'Open a recurring deposit', [
      number('Debit account number'),
      number('Monthly deposit (INR)'),
      text('Deposit tenure'),
    ]),
    service('close_fixed_deposit', 'Close a fixed deposit', [
      number('Deposit number'),
      text('Reason for closure'),
    ]),
    service('renew_fixed_deposit', 'Renew a fixed deposit', [
      number('Deposit number'),
      text('Renewal tenure'),
    ]),
    service('open_current_account', 'Open a current account', [
      text('Business name'),
      name,
      text('Business address'),
    ]),
    service('open_salary_account', 'Open a salary account', [
      name,
      text('Employer name'),
      text('Current address'),
    ]),
    service('open_minor_account', 'Open a minor account', [
      text('Minor full name'),
      text('Guardian full name'),
      text('Guardian relationship'),
    ]),
    service('joint_account', 'Request a joint account', [
      account,
      text('Joint holder full name'),
      text('Mode of operation'),
    ]),
    service('account_type_change', 'Change account type', [
      account,
      text('Requested account type'),
    ]),
    for (final entry in const {
      'home': 'home',
      'education': 'education',
      'vehicle': 'vehicle',
      'gold': 'gold',
      'agriculture': 'agricultural',
      'business': 'business',
      'mortgage': 'mortgage',
    }.entries)
      service(
        'apply_${entry.key}_loan',
        'Apply for a ${entry.value} loan',
        [name, number('Requested loan amount (INR)'), text('Loan purpose')],
        icon: Icons.request_quote_rounded,
        documents: loanDocs,
      ),
    service('close_loan', 'Request loan closure', [
      number('Loan account number'),
      text('Reason for closure'),
    ]),
    service('refund_after_account_closure', 'Request a refund after account closure', [
      name,
      number('Closed account number'),
      text('Refund amount and reason'),
    ]),
    service('locker_request', 'Request a bank locker', [
      name,
      choice('Locker size', ['Small', 'Medium', 'Large', 'Extra large']),
    ]),
    service('dormant_account', 'Reactivate a dormant account', [
      account,
      text('Reason for reactivation'),
    ]),
    service('pension_certificate', 'Request a pension certificate', [
      text('PPO number'),
      text('Month and year'),
    ]),
    service('bank_complaint', 'Submit a bank service complaint', [
      account,
      text('Complaint details'),
    ]),
  ];
}
