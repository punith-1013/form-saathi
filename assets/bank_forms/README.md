# Bank source forms

These are copies of the banks' published individual account-opening forms. The app displays the English source pages as images and overlays selected answers. The PDFs in this folder retain the downloaded originals. Source pages are bundled for offline use.

| Bank | Original file | Source |
| --- | --- | --- |
| Canara Bank | canara_account.pdf | https://www.canarabank.bank.in/documents/d/guest/NF-1018-%20Account%20Opening%20Form%20For%20Resident%20Individual%28English%29-1 |
| Bank of Baroda | bob_account.pdf | https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/personal/aof-individual-hindi-english-combined-02-16.pdf |
| State Bank of India | sbi_account.pdf | https://sbi.co.in/documents/16012/1557541/121120-Account%2BOpening%2BForm%2Bfor%2BIndividuals.pdf/ |
| Axis Bank | axis_account.pdf | https://www.axisbank.com/docs/default-source/business-banking/savings-current-account-opening-form.pdf |
| Punjab National Bank | pnb_account.pdf | https://www.pnbindia.in/document/download-form/aof_revised.pdf |
| Bank of Maharashtra | bom_account.pdf | https://bankofmaharashtra.bank.in/writereaddata/documentlibrary/06d12e0a-8814-49fe-ba14-c64233990720.pdf |

The Bank of Baroda preview uses the English half of its bilingual PDF. Forms may change, and some downloaded versions are older. Confirm the current form with the bank before use.

## Coverage and limitations

The six banks above have source layouts for individual savings-account opening.
The following additional published forms are bundled.

| Bank | Services | Original | Source |
| --- | --- | --- | --- |
| Bank of Baroda | NEFT/RTGS | bob_neft.pdf | https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/05-25/rtgs-neft-paying-slip-05-11.pdf |
| Bank of Baroda | Debit card | bob_debit.pdf | https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/pdfs2/2025/25-09/revised-debit-card-application-form-a4-eng-06-23.pdf |
| Bank of Baroda | Account closure, address update, cheque book, email update, statement, mobile/internet banking, stop cheque | bob_request.pdf | https://bankofbaroda.bank.in/-/media/project/bob/countrywebsites/india/content/download-forms/personal/you-can-see-below-links-also/revised-customer-request-form-10-18.pdf |
| Axis Bank | Account closure | axis_closure.pdf | https://www.axisbank.com/docs/default-source/download-document/personal/accounts/casa-closure-form.pdf |
| IDFC FIRST Bank | Cash deposit | idfc_deposit.pdf | https://www.idfcfirst.bank.in/content/dam/IDFCFirstBank/form-center/account-services/Cash-Cheque-Deposit-Slip-V1.pdf |
| IDFC FIRST Bank | Cash withdrawal | idfc_withdraw.pdf | https://www.idfcfirst.bank.in/content/dam/idfcfirstbank/pdf/account-services/Cash-Withdrawal-Slip.pdf |

Further official form copies are available in the in-app **Published bank forms**
section. These are reference PDFs. Guided filling is provided only for bank and
service combinations with a mapped source layout.

| Bank | Service forms available in the app | Notes |
| --- | --- | --- |
| Bank of Baroda | NEFT/RTGS, debit card, account closure, address, email, statement, mobile/internet banking, stop cheque, cheque book, home loan, credit card, NACH, corporate internet banking | Customer request form covers the listed account services. |
| Axis Bank | NEFT/RTGS, debit card, fixed deposit opening/closure, nomination, selected account services, standing instruction | The standing instruction and debit card forms have product-specific eligibility. |
| State Bank of India | Customer request form for account updates and common service requests | Includes cheque book, account closure, nomination, debit card and locker request sections. |
| Punjab National Bank | Customer request form, debit card, fixed deposit, nomination, home loan | Customer request form contains multiple service sections. |
| Canara Bank | Customer request form, fixed/recurring deposit, nomination in English and Kannada, personal/education/vehicle loan, home/mortgage loan, business loan, locker agreement | Loan and deposit forms can be lengthy and may require manual completion. |
| Bank of Maharashtra | Customer request form for account updates and selected services | Complete the applicable service section. |
| IDFC FIRST Bank | NEFT/RTGS, stop cheque, standing instruction, account closure, fixed deposit opening/closure, business loan, locker | Some guided layouts cover only part of the original form. |

All newly added originals are stored in originals/, except earlier Bank of
Baroda copies which remain at the top level of assets/bank_forms/. Their URLs
and service mappings are maintained in lib/data/published_bank_forms.dart.
Confirm the current version and any required signatures or supporting documents
with the bank before submitting.

## Expanded official forms (December 2026)

The app now bundles additional copies downloaded from the banks' public form
centres. These are source references; only existing mapped layouts are
overlaid with answers. A service request form or pay-in slip does not replace a
separate application when the bank requires one.

| Bank | Added services/forms |
| --- | --- |
| HDFC Bank | Individual savings/current account opening; combined account closure; NEFT/RTGS; cash/cheque deposit (English/Kannada); FD/RD pay-in slip; personal and education loan applications; locker instructions; nomination; debit-card block; debit-card bill-pay/standing instruction. |
| ICICI Bank | Cash/cheque deposit and cash withdrawal (English/Hindi/Kannada); RTGS/NEFT (Hindi/Kannada); customer detail updates; refund after account closure; account/deposit nomination; credit-card application, replacement and supplementary-card requests; credit-card auto-debit; personal and home loan forms; dormant-account request; complaint form. |
| Union Bank of India | Individual savings/term deposit opening and nomination (Kannada); general service request (Kannada); cash/cheque deposit (Kannada); locker; debit card; personal, housing, education and vehicle loan forms (Kannada). |

Official source pages: [HDFC personal forms centre](https://www.hdfc.bank.in/resources/forms-centre/forms-centre-personal), [ICICI personal form centre](https://www.icici.bank.in/personal-banking/form-center), [ICICI cash/deposit/withdrawal/NEFT form centre](https://www.icici.bank.in/ms/form-center/cash-deposit/deposit.html), and [Union Bank download forms](https://www.unionbankofindia.bank.in/en/common/download-forms).

Coverage limits: ICICI's regular savings-account opening is provided through its
online application journey; no downloadable resident-individual opening PDF was
added here. ICICI's bundled closure document requests a refund after closure,
not the closure itself. HDFC's FD/RD document is a pay-in slip, not a complete
FD application. HDFC's public forms centre did not provide a standalone cash
withdrawal slip in the reviewed documents. Do not treat those references as
equivalent forms. Confirm branch requirements and current versions with the
bank before use.

The app uses the relevant English pages of bilingual forms. Source layouts cover
selected fields. Declarations, signatures, photographs, office-use areas and
unmapped fields remain for the user to review or complete. Some services require
additional documents or separate forms. Other bank/service combinations use
FormSaathi samples. Check the current requirements with the bank. The preview is
a draft and does not submit an application.

To add a source layout, obtain the matching bank's public form, retain the original and source URL, render the required pages into pages/<bank>/, register the asset folder in pubspec.yaml, and add the template and verified field positions to BankFormTemplates. Update tests and visually compare the resulting PDF against the source.
