/// Published bank documents available to view inside FormSaathi.
/// Some are reference-only until all their fields have been mapped.
class PublishedBankForm {
  const PublishedBankForm(
    this.bank,
    this.serviceId,
    this.file,
    this.sourceUrl, {
    this.title = 'Official bank form',
    this.alsoFor = const [],
    this.assetPath,
    this.note = 'Reference copy. Complete unmapped sections with the bank.',
  });

  final String bank, serviceId, file, sourceUrl, note;
  final String title;
  final List<String> alsoFor;
  final String? assetPath;
  bool supports(String id) => serviceId == id || alsoFor.contains(id);
  String get asset => assetPath ?? 'assets/bank_forms/originals/$file.pdf';
}

String _normalizePublishedBank(String raw) {
  final lower = raw.trim().toLowerCase();
  return switch (lower) {
    'sbi' || 'state bank of india' => 'state bank of india',
    'union bank' || 'union bank of india' => 'union bank of india',
    _ => lower,
  };
}

/// Find the published document for the selected institution and service.
List<PublishedBankForm> publishedFormsFor(String serviceId, String bankAndBranch) {
  final bank = RegExp(r'^Bank:\s*(.+)$', caseSensitive: false, multiLine: true)
      .firstMatch(bankAndBranch)
      ?.group(1)
      ?.trim();
  if (bank == null || bank.isEmpty) return const [];
  final normalized = _normalizePublishedBank(bank);
  return publishedBankForms
      .where(
        (form) =>
            _normalizePublishedBank(form.bank) == normalized &&
            form.supports(serviceId),
      )
      .toList();
}

const publishedBankForms = <PublishedBankForm>[
  // HDFC Bank forms from its official personal forms centre.
  PublishedBankForm(
    'HDFC Bank', 'bank_savings_account', 'hdfc_account_open',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/personal-banking/account-openings/Account%20Opening%20Form%20-%20For%20Individuals%20(%20for%20opening%20Regular%20Savings%20Account,%20Basic%20Savings%20Bank%20Deposit%20Account,%20Individual%20Current%20Account).pdf',
    title: 'Individual savings/current account opening',
    note: 'Official individual account opening form. Check account type and current KYC requirements with the branch.',
  ),
  PublishedBankForm(
    'HDFC Bank', 'close_bank_account', 'hdfc_account_close',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/personal-banking/account-closure/Combined%20Account%20Closure.pdf',
    title: 'Combined account closure',
  ),
  PublishedBankForm(
    'HDFC Bank', 'neft_rtgs_transfer', 'hdfc_neft_rtgs',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/personal-banking/common-requests/RTGS-NEFT%20Combine%20Form.pdf',
    title: 'NEFT/RTGS request',
  ),
  PublishedBankForm(
    'HDFC Bank', 'deposit_cash', 'hdfc_deposit_kn',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/personal-banking/resources/forms-centre/forms-center-personal/pdf/forms-in-regional-languages/deposite-slip-kannada.pdf',
    title: 'Cash/cheque deposit slip (English/Kannada)',
    note: 'Deposit slip; fill the amount and denomination details and verify the current branch instructions.',
  ),
  PublishedBankForm(
    'HDFC Bank', 'open_fixed_deposit', 'hdfc_fd_slip',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/personal-banking/fixed-deposit/fixed-deposit-recurring-deposit-payin-slip.pdf',
    alsoFor: ['deposit_recurring'], title: 'Fixed/recurring deposit pay-in slip',
    note: 'Pay-in slip for FD/RD funding. It is not a complete FD application form.',
  ),
  PublishedBankForm(
    'HDFC Bank', 'apply_personal_loan', 'hdfc_personal_loan',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/personal-banking/loan/Application%20form%20-%20Unsecured%20Loans.pdf',
    title: 'Unsecured/personal loan application',
  ),
  PublishedBankForm(
    'HDFC Bank', 'apply_education_loan', 'hdfc_education_loan',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/retail-assets-loans/Application%20Form%20-%20Education%20Loan.pdf',
    title: 'Education loan application',
  ),
  PublishedBankForm(
    'HDFC Bank', 'locker_request', 'hdfc_locker',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/personal-banking/locker/Common%20Instruction%20Form%20For%20Locker.pdf',
    title: 'Common locker instructions',
  ),
  PublishedBankForm(
    'HDFC Bank', 'update_nomination', 'hdfc_nomination',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/personal-banking/nomination/Multiple-Nomination-Form.pdf',
    title: 'Multiple nomination form',
  ),
  PublishedBankForm(
    'HDFC Bank', 'block_debit_card', 'hdfc_debit_block',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/debit-cards/Blocking%20ATM%20and%20Debit%20Card%20Form.pdf',
    title: 'ATM/debit card block request',
  ),
  PublishedBankForm(
    'HDFC Bank', 'standing_instruction', 'hdfc_billpay_si',
    'https://www.hdfc.bank.in/content/dam/hdfcbankpws/in/en/pdf/forms-centre/debit-cards/BillPay%20and%20SI%20on%20DC%20Application%20Form.pdf',
    title: 'BillPay/standing instruction on debit card',
  ),
  // ICICI Bank forms: cash slips and downloadable personal banking requests.
  PublishedBankForm(
    'ICICI Bank', 'deposit_cash', 'icici_cash_deposit_kn',
    'https://www.icici.bank.in/content/dam/icicibank/managed-assets/docs/form-center/cash-deposit-pay-in-slip-bilingual-english-hindi-Kannada.pdf',
    title: 'Cash/cheque deposit slip (English/Hindi/Kannada)',
  ),
  PublishedBankForm(
    'ICICI Bank', 'withdraw_cash', 'icici_withdraw_kn',
    'https://www.icici.bank.in/content/dam/icicibank/managed-assets/docs/form-center/withdrawal-slip-english-hindi-Kannada.pdf',
    title: 'Cash withdrawal slip (English/Hindi/Kannada)',
  ),
  PublishedBankForm(
    'ICICI Bank', 'neft_rtgs_transfer', 'icici_neft_kn',
    'https://www.icici.bank.in/content/dam/icicibank/managed-assets/docs/form-center/application-for-funds-transfer-through-rtgs-neft-Hindi-Kannada.pdf',
    title: 'RTGS/NEFT transfer form (Hindi/Kannada)',
  ),
  PublishedBankForm(
    'ICICI Bank', 'update_mobile_number', 'icici_customer_update',
    'https://www.icici.bank.in/content/dam/credit-cards/Customer-Details-Updation-Form.pdf',
    alsoFor: ['update_address', 'update_email', 'update_kyc'],
    title: 'Customer details update form',
  ),
  PublishedBankForm(
    'ICICI Bank', 'refund_after_account_closure', 'icici_account_close_refund',
    'https://www.icici.bank.in/content/dam/credit-cards/Req_refund_closure.pdf',
    title: 'Refund request after account closure',
    note: 'This is for refund of an amount after closure, not the account-closure request itself. Confirm the closure form with ICICI.',
  ),
  PublishedBankForm(
    'ICICI Bank', 'update_nomination', 'icici_nomination',
    'https://www.icici.bank.in/content/dam/icicibank/india/managed-assets/docs/pdf/nomination-form-for-accounts-and-deposits.pdf',
    title: 'Account/deposit nomination form',
  ),
  PublishedBankForm(
    'ICICI Bank', 'request_supplementary_credit_card_kn', 'icici_account_application_kn',
    'https://www.icici.bank.in/content/dam/icicibank/india/managed-assets/revamp-page-images/docs/pdf/application-form/common-and-emeradle-app-form-kannada.pdf',
    title: 'Credit card application and supplementary card request (Kannada)',
  ),
  PublishedBankForm(
    'ICICI Bank', 'replace_credit_card', 'icici_credit_replace',
    'https://www.icici.bank.in/content/dam/credit-cards/cc_replace.pdf',
    title: 'Credit card replacement request',
  ),
  PublishedBankForm(
    'ICICI Bank', 'request_supplementary_credit_card', 'icici_credit_supplementary',
    'https://www.icici.bank.in/content/dam/credit-cards/cc_sup.pdf',
    title: 'Supplementary credit card request',
  ),
  PublishedBankForm(
    'ICICI Bank', 'standing_instruction', 'icici_credit_auto_debit',
    'https://www.icici.bank.in/content/dam/credit-cards/cc_auto.pdf',
    title: 'Credit card auto-debit request',
    note: 'This authorises credit-card bill payment by auto-debit.',
  ),
  PublishedBankForm(
    'ICICI Bank', 'apply_personal_loan', 'icici_personal_loan',
    'https://www.icici.bank.in/content/dam/credit-cards/Agreement_PL.pdf',
    title: 'Personal loan credit facility form',
  ),
  PublishedBankForm(
    'ICICI Bank', 'apply_home_loan', 'icici_home_loan',
    'https://www.icici.bank.in/content/dam/credit-cards/home-loan-application-form.pdf',
    title: 'Home loan application',
  ),
  PublishedBankForm(
    'ICICI Bank', 'dormant_account', 'icici_dormant',
    'https://www.icici.bank.in/content/dam/icicibank/india/managed-assets/docs/pdf/inoperative-accounts-dormancy.pdf',
    title: 'Inoperative/dormant account request',
  ),
  PublishedBankForm(
    'ICICI Bank', 'bank_complaint', 'icici_complaint',
    'https://www.icici.bank.in/content/dam/icicibank/india/managed-assets/revamp-page-images/docs/pdf/complaint-form-step4.pdf',
    title: 'Customer complaint form',
  ),
  // Union Bank of India publishes its request, account, deposit, locker and loan forms.
  PublishedBankForm(
    'Union Bank of India', 'bank_savings_account', 'union_account_kn',
    'https://www.unionbankofindia.bank.in/pdf/Account-Opening-Form-for-Individuals-SB-TD-Nomination-Kannada.pdf',
    alsoFor: ['open_fixed_deposit', 'deposit_recurring', 'update_nomination'],
    title: 'Individual savings/term deposit account opening (Kannada)',
  ),
  PublishedBankForm(
    'Union Bank of India', 'update_mobile_number', 'union_service_req_kn',
    'https://www.unionbankofindia.bank.in/pdf/Service-Request-Form-Kannada.pdf',
    alsoFor: ['update_address', 'update_email', 'update_kyc', 'close_bank_account', 'request_cheque_book', 'stop_cheque', 'update_nomination', 'activate_mobile_banking', 'activate_internet_banking', 'request_statement', 'account_type_change', 'dormant_account'],
    title: 'Service request form (Kannada)',
    note: 'Multi-purpose service request form. Choose only the applicable request and verify all sections at the branch.',
  ),
  PublishedBankForm(
    'Union Bank of India', 'deposit_cash', 'union_deposit_kn',
    'https://www.unionbankofindia.bank.in/pdf/Deposit-Slip-Union-Bank-Kannada.pdf',
    title: 'Cash/cheque deposit slip (Kannada)',
  ),
  PublishedBankForm(
    'Union Bank of India', 'locker_request', 'union_locker_kn',
    'https://www.unionbankofindia.bank.in/pdf/Locker-Application-Single-Joint-Kannada.pdf',
    title: 'Single/joint locker application (Kannada)',
  ),
  PublishedBankForm(
    'Union Bank of India', 'apply_debit_card', 'union_debit',
    'https://www.unionbankofindia.bank.in/pdf/Debit%20Card%20Application.pdf',
    title: 'Debit card application',
  ),
  PublishedBankForm(
    'Union Bank of India', 'apply_personal_loan', 'union_personal_loan_kn',
    'https://www.unionbankofindia.bank.in/pdf/Personal-Loan-Application-Form-Kannada.pdf',
    title: 'Personal loan form (Kannada)',
  ),
  PublishedBankForm(
    'Union Bank of India', 'apply_home_loan', 'union_home_loan_kn',
    'https://www.unionbankofindia.bank.in/pdf/Housing-Loan-Application-Form-Kannada.pdf',
    alsoFor: ['apply_mortgage_loan'], title: 'Housing loan form (Kannada)',
  ),
  PublishedBankForm(
    'Union Bank of India', 'apply_education_loan', 'union_education_loan_kn',
    'https://www.unionbankofindia.bank.in/pdf/Education-Loan-Application-Form-Kannada.pdf',
    title: 'Education loan form (Kannada)',
  ),
  PublishedBankForm(
    'Union Bank of India', 'apply_vehicle_loan', 'union_vehicle_loan_kn',
    'https://www.unionbankofindia.bank.in/pdf/Vehicle-Loan-Application-Kannada.pdf',
    title: 'Vehicle loan form (Kannada)',
  ),
  PublishedBankForm(
    'Bank of Baroda',
    'neft_rtgs_transfer',
    'bob_neft',
    'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/05-25/rtgs-neft-paying-slip-05-11.pdf',
    assetPath: 'assets/bank_forms/bob_neft.pdf',
  ),
  PublishedBankForm(
    'Bank of Baroda',
    'apply_debit_card',
    'bob_debit',
    'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/pdfs2/2025/25-09/revised-debit-card-application-form-a4-eng-06-23.pdf',
    assetPath: 'assets/bank_forms/bob_debit.pdf',
  ),
  PublishedBankForm(
    'Bank of Baroda',
    'update_mobile_number',
    'bob_request',
    'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/personal/you-can-see-below-links-also/revised-customer-request-form-10-18.pdf',
    assetPath: 'assets/bank_forms/bob_request.pdf',
    alsoFor: [
      'update_address',
      'update_email',
      'update_kyc',
      'close_bank_account',
      'request_cheque_book',
      'stop_cheque',
      'activate_mobile_banking',
      'activate_internet_banking',
      'request_statement',
    ],
    note: 'General Bank of Baroda customer request form. Complete the relevant service section.',
  ),
  PublishedBankForm(
    'Axis Bank',
    'neft_rtgs_transfer',
    'axis_transfer',
    'https://www.axis.bank.in/docs/default-source/default-document-library/download-document/personal/accounts/rtgs-neft-request.pdf',
    note: 'Original NEFT/RTGS request. Complete transfer and authorization sections at the branch.',
  ),
  PublishedBankForm(
    'Axis Bank',
    'apply_debit_card',
    'axis_debit',
    'https://www.axis.bank.in/docs/default-source/default-document-library/download-document/personal/cards/debit-card-application-form-for-savings-account-customers-(burgundy).pdf',
    note: 'This published application is for eligible Burgundy savings-account customers.',
  ),
  PublishedBankForm(
    'Axis Bank',
    'open_fixed_deposit',
    'axis_fd',
    'https://www.axis.bank.in/docs/default-source/default-document-library/fixed-deposit-account-opening-form-for-existing-customers.pdf',
    note: 'Existing customers. Check the selected deposit type and remaining sections.',
  ),
  PublishedBankForm(
    'Axis Bank',
    'close_fixed_deposit',
    'axis_fd_close',
    'https://www.axis.bank.in/docs/default-source/default-document-library/term-deposit-closure-partial-withdrawal-request-form.pdf',
  ),
  PublishedBankForm(
    'Axis Bank',
    'update_nomination',
    'axis_nomination',
    'https://www.axis.bank.in/docs/default-source/download-document/personal/accounts/nomination-form-for-casatd-ri-and-nri.pdf',
  ),
  PublishedBankForm(
    'Axis Bank',
    'standing_instruction',
    'axis_standing',
    'https://www.axis.bank.in/docs/default-source/default-document-library/download-document/personal/cards/ecs-form(-standing-instruction-for-debiting-bank-account-towards-credit-card-payment).pdf',
    note:
        'This standing instruction form is for Burgundy credit card payments.',
  ),
  PublishedBankForm(
    'Axis Bank',
    'update_mobile_number',
    'axis_request',
    'https://www.axis.bank.in/docs/default-source/default-document-library/customer-request-form.pdf',
    alsoFor: [
      'update_address',
      'update_email',
      'update_kyc',
      'close_bank_account',
      'request_cheque_book',
      'stop_cheque',
      'activate_mobile_banking',
      'request_statement',
      'bank_complaint',
    ],
    note: 'General Axis customer request form. Select the relevant service section.',
  ),
  PublishedBankForm(
    'SBI',
    'update_mobile_number',
    'sbi_request',
    'https://sbi.bank.in/documents/53471/263971/Customer%2BRequest%2BForm-English.pdf/073e1162-e578-b106-eba6-d8145997ece3?download=true&t=1763105099808&version=1.0',
    alsoFor: [
      'update_address',
      'update_email',
      'update_kyc',
      'close_bank_account',
      'request_cheque_book',
      'stop_cheque',
      'update_nomination',
      'activate_mobile_banking',
      'request_statement',
      'locker_request',
      'account_type_change',
      'dormant_account',
      'apply_debit_card',
    ],
    note: 'SBI Customer Request Form. It includes cheque book, account closure, nomination and other service sections.',
  ),
  PublishedBankForm(
    'Punjab National Bank',
    'update_mobile_number',
    'pnb_request',
    'https://pnb.bank.in/downloadprocess.aspx?fid=4l%2Frim85j9BWKMRx0GaPPQ%3D%3D',
    alsoFor: [
      'update_address',
      'update_email',
      'update_kyc',
      'close_bank_account',
      'request_cheque_book',
      'stop_cheque',
      'update_nomination',
      'activate_mobile_banking',
      'request_statement',
      'locker_request',
      'account_type_change',
      'dormant_account',
    ],
    note:
        'PNB 1250 Customer Request Form. Choose the relevant request section.',
  ),
  PublishedBankForm(
    'Punjab National Bank',
    'apply_debit_card',
    'pnb_debit',
    'https://pnb.bank.in/downloadprocess.aspx?fid=zD0R7dawNTaojVlAcBuJtA%3D%3D',
  ),
  PublishedBankForm(
    'Punjab National Bank',
    'open_fixed_deposit',
    'pnb_fd',
    'https://pnb.bank.in/downloadprocess.aspx?fid=DLeV9TKVXWUD8SDMNvg3KA%3D%3D',
  ),
  PublishedBankForm(
    'Punjab National Bank',
    'update_nomination',
    'pnb_nomination',
    'https://pnb.bank.in/downloadprocess.aspx?fid=h2S72LHC%2BTgX%2BOxdp1tQhw%3D%3D',
  ),
  PublishedBankForm(
    'Punjab National Bank',
    'apply_home_loan',
    'pnb_home',
    'https://pnb.bank.in/downloadprocess.aspx?fid=C5tqbo9b4tAaqD%2Bbtod9zg%3D%3D',
    alsoFor: ['apply_mortgage_loan'],
  ),
  PublishedBankForm(
    'Canara Bank',
    'update_mobile_number',
    'canara_request',
    'https://www.canarabank.bank.in/documents/d/guest/NF%20993-Customer%20Request%20Form%20English%20Hindi-1',
    alsoFor: [
      'update_address',
      'update_email',
      'update_kyc',
      'close_bank_account',
      'request_cheque_book',
      'stop_cheque',
      'activate_mobile_banking',
      'activate_internet_banking',
      'request_statement',
      'bank_complaint',
    ],
    note: 'Canara customer request form. Complete only the section for your request.',
  ),
  PublishedBankForm(
    'Canara Bank',
    'open_fixed_deposit',
    'canara_fd',
    'https://www.canarabank.bank.in/documents/d/guest/NF-1049%20Application%20Form%20for%20Opening%20of%20Term%20Deposit%20Recurring%20Deposit%20Account%20(FOR%20EXISTING%20CUSTOMERS)-English-1',
    alsoFor: ['deposit_recurring'],
    note: 'Existing customers. Covers term deposit and recurring deposit opening.',
  ),
  PublishedBankForm(
    'Canara Bank',
    'apply_personal_loan',
    'canara_loan',
    'https://www.canarabank.bank.in/documents/d/guest/NF-965-1',
    alsoFor: ['apply_education_loan', 'apply_vehicle_loan'],
    note: 'Retail loan application for non-mortgage loans. Check the loan type with Canara.',
  ),
  PublishedBankForm(
    'Canara Bank',
    'apply_home_loan',
    'canara_home',
    'https://www.canarabank.bank.in/documents/d/guest/NF-964%20Loan%20application%20%E2%80%93%20Retail%20lending%20(relating%20to%20Mortgage%20transactions)%20ENGLISH%20HINDI-1',
    alsoFor: ['apply_mortgage_loan'],
    note: 'Retail loan form for mortgage transactions.',
  ),
  PublishedBankForm(
    'Canara Bank',
    'apply_business_loan',
    'canara_business',
    'https://www.canarabank.bank.in/documents/d/guest/nf-998-modified-on-23-03-2020-pdf-1',
  ),
  PublishedBankForm(
    'Bank of Maharashtra',
    'update_mobile_number',
    'bom_request',
    'https://bankofmaharashtra.bank.in/writereaddata/documentlibrary/f7d4345d-947f-4a65-8c3e-b73fc6563291.pdf',
    alsoFor: [
      'update_address',
      'update_email',
      'update_kyc',
      'request_cheque_book',
      'update_nomination',
      'activate_mobile_banking',
      'activate_internet_banking',
      'request_statement',
      'dormant_account',
      'pension_certificate',
    ],
    note: 'Bank of Maharashtra customer request form. Select the applicable service section.',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'neft_rtgs_transfer',
    'idfc_transfer',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-services/Fund-Transfer-Form-Applicable-for-Existing-Customers-Change-Size-V-6.pdf',
    note: 'Existing customers. Review signatures and any remaining fields with the bank.',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'stop_cheque',
    'idfc_stop',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-services/Stop-Payment-Request-V-2-new.pdf',
    note: 'The guided draft covers a single cheque. Other requests can be completed on the original.',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'standing_instruction',
    'idfc_standing',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-services/Standing-Instruction-Setup-Modification-Cancellation-Form-V-1-new.pdf',
    note: 'The guided draft covers setting up an instruction.',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'close_bank_account',
    'idfc_close',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-services/IDFC-First-Account-Closure-Request.pdf',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'open_fixed_deposit',
    'idfc_fd',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-opening/Deposit-Application-Form-Existing-Customers-V3.pdf',
    note: 'Existing customers. Review all remaining fields with the bank.',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'open_fixed_deposit',
    'idfc_fd_new',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-opening/New-to-Bank-Fixed-Deposit-Form-V9.pdf',
    note: 'New-to-bank customers. Reference copy for manual completion.',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'close_fixed_deposit',
    'idfc_liquidation',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-opening/02-FD-Recurring-Deposit-Liquidation-Form-V5.pdf',
    note: 'The guided draft covers full fixed-deposit liquidation.',
  ),
  PublishedBankForm(
    'Canara Bank',
    'update_nomination',
    'canara_nomination',
    'https://www.canarabank.bank.in/documents/d/guest/NF1099_Nomination%20Form_English-1',
    note: 'English form. The guided draft covers one nominee.',
  ),
  PublishedBankForm(
    'Canara Bank',
    'update_nomination',
    'canara_nomination_kn',
    'https://www.canarabank.bank.in/documents/d/guest/NF1099Kannada-1',
    note: 'Kannada original for manual completion.',
  ),
  PublishedBankForm(
    'Canara Bank',
    'locker_request',
    'canara_locker',
    'https://www.canarabank.bank.in/documents/d/guest/locker-agreement-nf285',
  ),
  PublishedBankForm(
    'Bank of Baroda',
    'apply_home_loan',
    'bob_home',
    'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/personal/loans/home-loan-application-form-21-02.pdf',
  ),
  PublishedBankForm(
    'Bank of Baroda',
    'apply_credit_card',
    'bob_credit',
    'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/pdfs2/2025/25-04/application-form-03-10.pdf',
  ),
  PublishedBankForm(
    'Bank of Baroda',
    'nach_mandate',
    'bob_nach',
    'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/pdfs2/2026/26-05/nach-mandate-new-25-13.pdf',
  ),
  PublishedBankForm(
    'Bank of Baroda',
    'corporate_internet_banking',
    'bob_corporate',
    'https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/personal/net-banking-form-for-corporate-users-28-17.pdf',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'apply_business_loan',
    'idfc_business',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/loans/Business-Loans-Application-Form-Term-Loan-updated.pdf',
  ),
  PublishedBankForm(
    'IDFC FIRST Bank',
    'locker_request',
    'idfc_locker',
    'https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/locker/Locker-Application-cum-Terms-and-Conditions-for-Single-Hirer.pdf',
  ),
];
