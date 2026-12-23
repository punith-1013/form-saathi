import 'package:flutter/services.dart';

import '../models/guided_form_template.dart';

/// Pre-mapped structured templates for common banking & Karnataka public forms.
/// Every step stores normalized coordinates (`0.0..1.0`) relative to the image.
final List<FormTemplate> guidedFormTemplates = [
  // 1. Canara Bank Savings Account Opening Form (8 steps matching reference)
  FormTemplate(
    id: 'canara_savings',
    nameEn: 'Canara Bank Savings Account Form',
    nameKn: 'ಕೆನರಾ ಬ್ಯಾಂಕ್ ಉಳಿತಾಯ ಖಾತೆ ಫಾರ್ಮ್',
    shortNameEn: 'Canara Bank Savings Form',
    shortNameKn: 'ಕೆನರಾ ಬ್ಯಾಂಕ್ ಉಳಿತಾಯ ಫಾರ್ಮ್',
    catalogueFormTitle: 'Open a savings account',
    institutionKeywords: [
      'canara',
      'canara bank',
      'cnrb',
      'ಕೆನರಾ',
    ],
    keywords: [
      'canara',
      'canara bank',
      'cnrb',
      'savings bank',
      'savings account',
      'account opening',
      'ಕೆನರಾ',
      'ಉಳಿತಾಯ ಖಾತೆ',
    ],
    steps: [
      FormSectionStep(
        id: 'branch_date',
        order: 1,
        titleEn: 'BRANCH & DATE',
        titleKn: 'ಶಾಖೆ ಮತ್ತು ದಿನಾಂಕ',
        instructionEn: 'Write your Canara Bank branch name and today’s date.',
        instructionKn: 'ನಿಮ್ಮ ಕೆನರಾ ಬ್ಯಾಂಕ್ ಶಾಖೆಯ ಹೆಸರು ಮತ್ತು ಇಂದಿನ ದಿನಾಂಕ ಬರೆಯಿರಿ.',
        hintEn: 'Use DD/MM/YYYY format for the date.',
        hintKn: 'ದಿನಾಂಕವನ್ನು DD/MM/YYYY ಮಾದರಿಯಲ್ಲಿ ಬರೆಯಿರಿ.',
        exampleEn: 'MG Road, Bengaluru · 24/12/2026',
        exampleKn: 'ಎಂಜಿ ರೋಡ್, ಬೆಂಗಳೂರು · 24/12/2026',
        placeholderEn: 'Branch name and date',
        placeholderKn: 'ಶಾಖೆಯ ಹೆಸರು ಮತ್ತು ದಿನಾಂಕ',
        normalizedRect: Rect.fromLTRB(0.05, 0.12, 0.95, 0.21),
        catalogueFieldLabel: 'Branch / IFSC',
      ),
      FormSectionStep(
        id: 'account_type',
        order: 2,
        titleEn: 'ACCOUNT TYPE & MODE',
        titleKn: 'ಖಾತೆ ಪ್ರಕಾರ ಮತ್ತು ವಿಧಾನ',
        instructionEn:
            'Tick Savings Account (SB) and choose Single or Joint operation.',
        instructionKn:
            'ಉಳಿತಾಯ ಖಾತೆ (SB) ಗುರುತು ಮಾಡಿ ಮತ್ತು ಏಕ ಅಥವಾ ಜಂಟಿ ಖಾತೆ ಆಯ್ಕೆಮಾಡಿ.',
        hintEn: 'Most individual applicants select SB – Single.',
        hintKn: 'ಹೆಚ್ಚಿನ ವೈಯಕ್ತಿಕ ಅರ್ಜಿದಾರರು SB – ಏಕ ಖಾತೆ ಆಯ್ಕೆಮಾಡುತ್ತಾರೆ.',
        exampleEn: 'Savings Account (Single)',
        exampleKn: 'ಉಳಿತಾಯ ಖಾತೆ (ಏಕ)',
        placeholderEn: 'e.g. Savings Account (Single)',
        placeholderKn: 'ಉದಾ: ಉಳಿತಾಯ ಖಾತೆ (ಏಕ)',
        normalizedRect: Rect.fromLTRB(0.05, 0.22, 0.95, 0.34),
        catalogueFieldLabel: 'Account type',
      ),
      FormSectionStep(
        id: 'full_name',
        order: 3,
        titleEn: "APPLICANT'S FULL NAME",
        titleKn: 'ಅರ್ಜಿದಾರರ ಪೂರ್ಣ ಹೆಸರು',
        instructionEn:
            'Write your full name in BLOCK LETTERS matching your Aadhaar card.',
        instructionKn:
            'ನಿಮ್ಮ ಪೂರ್ಣ ಹೆಸರನ್ನು ಆಧಾರ್ ಕಾರ್ಡ್‌ನಲ್ಲಿರುವಂತೆ ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಬರೆಯಿರಿ.',
        hintEn: 'Do not use prefixes like Mr./Ms./Mrs.',
        hintKn: 'ಶ್ರೀ/ಶ್ರೀಮತಿ ಮುಂತಾದ ಪೂರ್ವಪದಗಳನ್ನು ಬಳಸಬೇಡಿ.',
        exampleEn: 'RAMESH K',
        exampleKn: 'ರಮೇಶ್ ಕೆ',
        placeholderEn: 'FULL NAME IN BLOCK LETTERS',
        placeholderKn: 'ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಪೂರ್ಣ ಹೆಸರು',
        normalizedRect: Rect.fromLTRB(0.05, 0.36, 0.95, 0.49),
        catalogueFieldLabel: 'Full name',
      ),
      FormSectionStep(
        id: 'father_guardian',
        order: 4,
        titleEn: 'FATHER / GUARDIAN NAME',
        titleKn: 'ತಂದೆ / ಪೋಷಕರ ಹೆಸರು',
        instructionEn:
            'Write your father’s, spouse’s, or legal guardian’s full name.',
        instructionKn:
            'ನಿಮ್ಮ ತಂದೆ, ಪತಿ/ಪತ್ನಿ ಅಥವಾ ಪೋಷಕರ ಪೂರ್ಣ ಹೆಸರನ್ನು ಬರೆಯಿರಿ.',
        hintEn: 'Leave one empty box between first and last name.',
        hintKn: 'ಮೊದಲ ಮತ್ತು ಕೊನೆಯ ಹೆಸರಿನ ನಡುವೆ ಒಂದು ಖಾಲಿ ಬಾಕ್ಸ್ ಬಿಡಿ.',
        exampleEn: 'KRISHNAPPA R',
        exampleKn: 'ಕೃಷ್ಣಪ್ಪ ಆರ್',
        placeholderEn: 'Father / Guardian full name',
        placeholderKn: 'ತಂದೆ / ಪೋಷಕರ ಪೂರ್ಣ ಹೆಸರು',
        normalizedRect: Rect.fromLTRB(0.05, 0.50, 0.95, 0.60),
        catalogueFieldLabel: 'Father / spouse name',
      ),
      FormSectionStep(
        id: 'dob_gender',
        order: 5,
        titleEn: 'DATE OF BIRTH & GENDER',
        titleKn: 'ಹುಟ್ಟಿದ ದಿನಾಂಕ ಮತ್ತು ಲಿಂಗ',
        instructionEn:
            'Fill your date of birth as on Aadhaar/PAN and tick your gender.',
        instructionKn:
            'ಆಧಾರ್/ಪ್ಯಾನ್‌ನಲ್ಲಿರುವಂತೆ ಹುಟ್ಟಿದ ದಿನಾಂಕ ಬರೆದು ಲಿಂಗವನ್ನು ಗುರುತು ಮಾಡಿ.',
        hintEn: 'Write one digit per box (DD / MM / YYYY).',
        hintKn: 'ಪ್ರತಿ ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಒಂದು ಅಂಕಿಯನ್ನು ಬರೆಯಿರಿ (DD / MM / YYYY).',
        exampleEn: '15/08/1992 · Male',
        exampleKn: '15/08/1992 · ಪುರುಷ',
        placeholderEn: 'DD/MM/YYYY · Gender',
        placeholderKn: 'DD/MM/YYYY · ಲಿಂಗ',
        normalizedRect: Rect.fromLTRB(0.05, 0.61, 0.95, 0.70),
        catalogueFieldLabel: 'Date of birth',
      ),
      FormSectionStep(
        id: 'address_pin',
        order: 6,
        titleEn: 'CURRENT ADDRESS & PIN CODE',
        titleKn: 'ಪ್ರಸ್ತುತ ವಿಳಾಸ ಮತ್ತು ಪಿನ್ ಕೋಡ್',
        instructionEn:
            'Write your house number, street, village/city, district, and 6-digit PIN.',
        instructionKn:
            'ಮನೆ ಸಂಖ್ಯೆ, ಬೀದಿ, ಊರು/ನಗರ, ಜಿಲ್ಲೆ ಮತ್ತು 6-ಅಂಕಿಯ ಪಿನ್ ಕೋಡ್ ಬರೆಯಿರಿ.',
        hintEn: 'Match your Aadhaar or address proof document.',
        hintKn: 'ಆಧಾರ್ ಅಥವಾ ವಿಳಾಸ ಪುರಾವೆಯಲ್ಲಿರುವಂತೆ ಬರೆಯಿರಿ.',
        exampleEn: 'No. 14, 2nd Cross, Mysuru - 570001',
        exampleKn: 'ನಂ. 14, 2ನೇ ಕ್ರಾಸ್, ಮೈಸೂರು - 570001',
        placeholderEn: 'Full residential address with PIN',
        placeholderKn: 'ಪಿನ್ ಕೋಡ್ ಸಹಿತ ಪೂರ್ಣ ವಿಳಾಸ',
        normalizedRect: Rect.fromLTRB(0.05, 0.71, 0.95, 0.80),
        catalogueFieldLabel: 'Address',
      ),
      FormSectionStep(
        id: 'mobile_kyc',
        order: 7,
        titleEn: 'MOBILE, AADHAAR & PAN',
        titleKn: 'ಮೊಬೈಲ್, ಆಧಾರ್ ಮತ್ತು ಪ್ಯಾನ್',
        instructionEn:
            'Enter your 10-digit mobile number along with Aadhaar or PAN number.',
        instructionKn:
            'ನಿಮ್ಮ 10-ಅಂಕಿಯ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ಮತ್ತು ಆಧಾರ್ ಅಥವಾ ಪ್ಯಾನ್ ಸಂಖ್ಯೆ ಬರೆಯಿರಿ.',
        hintEn: 'Never write ATM PIN, OTP, or passwords on the form.',
        hintKn: 'ಫಾರ್ಮ್‌ನಲ್ಲಿ OTP, ATM PIN ಅಥವಾ ಪಾಸ್‌ವರ್ಡ್ ಬರೆಯಬೇಡಿ.',
        exampleEn: '9876543210 · PAN: ABCDE1234F',
        exampleKn: '9876543210 · ಪ್ಯಾನ್: ABCDE1234F',
        placeholderEn: 'Mobile number & Aadhaar / PAN',
        placeholderKn: 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ಮತ್ತು ಆಧಾರ್ / ಪ್ಯಾನ್',
        normalizedRect: Rect.fromLTRB(0.05, 0.81, 0.95, 0.89),
        keyboardType: TextInputType.phone,
        catalogueFieldLabel: 'Mobile number',
      ),
      FormSectionStep(
        id: 'nominee_signature',
        order: 8,
        titleEn: 'NOMINEE & SIGNATURE',
        titleKn: 'ನಾಮಿನಿ ಮತ್ತು ಸಹಿ',
        instructionEn:
            'Add a nominee name & relationship, then sign inside the box in black/blue ink.',
        instructionKn:
            'ನಾಮಿನಿಯ ಹೆಸರು ಮತ್ತು ಸಂಬಂಧ ಬರೆದು, ಕಪ್ಪು ಅಥವಾ ನೀಲಿ ಶಾಯಿಯಲ್ಲಿ ಸಹಿ ಮಾಡಿ.',
        hintEn: 'Sign inside the dotted box only — do not cross the border.',
        hintKn: 'ಗಡಿಯ ಒಳಗೆ ಮಾತ್ರ ಸಹಿ ಮಾಡಿ.',
        exampleEn: 'Nominee: SAVITHA R (Spouse)',
        exampleKn: 'ನಾಮಿನಿ: ಸವಿತಾ ಆರ್ (ಪತ್ನಿ)',
        placeholderEn: 'Nominee name (Relationship)',
        placeholderKn: 'ನಾಮಿನಿಯ ಹೆಸರು (ಸಂಬಂಧ)',
        normalizedRect: Rect.fromLTRB(0.05, 0.90, 0.95, 0.97),
        catalogueFieldLabel: 'Nominee name',
      ),
    ],
  ),

  // 2. SBI Savings Account Opening Form (7 steps)
  FormTemplate(
    id: 'sbi_savings',
    nameEn: 'SBI Account Opening Form',
    nameKn: 'SBI ಖಾತೆ ತೆರೆಯುವ ಫಾರ್ಮ್',
    shortNameEn: 'SBI Account Form',
    shortNameKn: 'SBI ಖಾತೆ ಫಾರ್ಮ್',
    catalogueFormTitle: 'Open a savings account',
    institutionKeywords: [
      'state bank of india',
      'sbi',
      'sbin',
      'ಭಾರತೀಯ ಸ್ಟೇಟ್ ಬ್ಯಾಂಕ್',
      'ಎಸ್‌ಬಿಐ',
    ],
    keywords: [
      'state bank of india',
      'sbi',
      'sbin',
      'cif number',
      'personal segment',
      'ಭಾರತೀಯ ಸ್ಟೇಟ್ ಬ್ಯಾಂಕ್',
      'ಎಸ್‌ಬಿಐ',
    ],
    steps: [
      FormSectionStep(
        id: 'sbi_branch',
        order: 1,
        titleEn: 'BRANCH NAME & CODE',
        titleKn: 'ಶಾಖೆಯ ಹೆಸರು ಮತ್ತು ಕೋಡ್',
        instructionEn:
            'Write the SBI branch name, branch code, and today’s date.',
        instructionKn: 'SBI ಶಾಖೆಯ ಹೆಸರು, ಶಾಖೆ ಕೋಡ್ ಮತ್ತು ಇಂದಿನ ದಿನಾಂಕ ಬರೆಯಿರಿ.',
        hintEn: 'Ask the help desk if you do not know the branch code.',
        hintKn: 'ಶಾಖೆ ಕೋಡ್ ತಿಳಿಯದಿದ್ದರೆ ಸಹಾಯ ಕೌಂಟರ್‌ನಲ್ಲಿ ಕೇಳಿ.',
        exampleEn: 'Jayanagar Branch · 24/12/2026',
        exampleKn: 'ಜಯನಗರ ಶಾಖೆ · 24/12/2026',
        placeholderEn: 'SBI branch name and date',
        placeholderKn: 'SBI ಶಾಖೆಯ ಹೆಸರು ಮತ್ತು ದಿನಾಂಕ',
        normalizedRect: Rect.fromLTRB(0.05, 0.11, 0.95, 0.21),
        catalogueFieldLabel: 'Branch / IFSC',
      ),
      FormSectionStep(
        id: 'sbi_name',
        order: 2,
        titleEn: 'FULL NAME (BLOCK LETTERS)',
        titleKn: 'ಪೂರ್ಣ ಹೆಸರು (ದೊಡ್ಡ ಅಕ್ಷರಗಳು)',
        instructionEn:
            'Write your first, middle, and last name in capital letters.',
        instructionKn: 'ನಿಮ್ಮ ಪೂರ್ಣ ಹೆಸರನ್ನು ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಬರೆಯಿರಿ.',
        hintEn: 'Do not use Mr., Mrs., or Ms.',
        hintKn: 'ಶ್ರೀ/ಶ್ರೀಮತಿ ಬಳಸಬೇಡಿ.',
        exampleEn: 'ANITA DEVI S',
        exampleKn: 'ಅನಿತಾ ದೇವಿ ಎಸ್',
        placeholderEn: 'First Middle Last name',
        placeholderKn: 'ಪೂರ್ಣ ಹೆಸರು',
        normalizedRect: Rect.fromLTRB(0.05, 0.23, 0.95, 0.35),
        catalogueFieldLabel: 'Full name',
      ),
      FormSectionStep(
        id: 'sbi_dob',
        order: 3,
        titleEn: 'DATE OF BIRTH & GENDER',
        titleKn: 'ಹುಟ್ಟಿದ ದಿನಾಂಕ ಮತ್ತು ಲಿಂಗ',
        instructionEn: 'Write your birth date and tick Male / Female / Other.',
        instructionKn: 'ನಿಮ್ಮ ಹುಟ್ಟಿದ ದಿನಾಂಕ ಬರೆದು ಲಿಂಗವನ್ನು ಗುರುತು ಮಾಡಿ.',
        hintEn: 'Use DD/MM/YYYY format.',
        hintKn: 'DD/MM/YYYY ಮಾದರಿ ಬಳಸಿ.',
        exampleEn: '02/06/1995 · Female',
        exampleKn: '02/06/1995 · ಮಹಿಳೆ',
        placeholderEn: 'DD/MM/YYYY · Gender',
        placeholderKn: 'DD/MM/YYYY · ಲಿಂಗ',
        normalizedRect: Rect.fromLTRB(0.05, 0.37, 0.95, 0.47),
        catalogueFieldLabel: 'Date of birth',
      ),
      FormSectionStep(
        id: 'sbi_guardian',
        order: 4,
        titleEn: 'FATHER / SPOUSE NAME',
        titleKn: 'ತಂದೆ / ಪತಿ / ಪತ್ನಿ ಹೆಸರು',
        instructionEn: 'Enter your father’s or spouse’s name as on your ID.',
        instructionKn:
            'ಗುರುತಿನ ಚೀಟಿಯಲ್ಲಿರುವಂತೆ ತಂದೆ ಅಥವಾ ಪತಿ/ಪತ್ನಿಯ ಹೆಸರು ಬರೆಯಿರಿ.',
        hintEn: 'Write clearly in capital letters.',
        hintKn: 'ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಸ್ಪಷ್ಟವಾಗಿ ಬರೆಯಿರಿ.',
        exampleEn: 'SURESH BABU',
        exampleKn: 'ಸುರೇಶ್ ಬಾಬು',
        placeholderEn: 'Father / Spouse name',
        placeholderKn: 'ತಂದೆ / ಪತಿ / ಪತ್ನಿ ಹೆಸರು',
        normalizedRect: Rect.fromLTRB(0.05, 0.49, 0.95, 0.59),
        catalogueFieldLabel: 'Father / spouse name',
      ),
      FormSectionStep(
        id: 'sbi_address',
        order: 5,
        titleEn: 'ADDRESS & PIN CODE',
        titleKn: 'ವಿಳಾಸ ಮತ್ತು ಪಿನ್ ಕೋಡ್',
        instructionEn: 'Write your permanent residential address and PIN code.',
        instructionKn: 'ನಿಮ್ಮ ಶಾಶ್ವತ ವಿಳಾಸ ಮತ್ತು ಪಿನ್ ಕೋಡ್ ಬರೆಯಿರಿ.',
        hintEn: 'Ensure it matches your attached KYC proof.',
        hintKn: 'ಲಗತ್ತಿಸಿದ KYC ದಾಖಲೆಯೊಂದಿಗೆ ಹೊಂದಿಕೆಯಾಗಬೇಕು.',
        exampleEn: '42, 4th Main, Hubballi - 580020',
        exampleKn: '42, 4ನೇ ಮೇನ್, ಹುಬ್ಬಳ್ಳಿ - 580020',
        placeholderEn: 'Address with 6-digit PIN',
        placeholderKn: 'ಪಿನ್ ಕೋಡ್ ಸಹಿತ ವಿಳಾಸ',
        normalizedRect: Rect.fromLTRB(0.05, 0.61, 0.95, 0.74),
        catalogueFieldLabel: 'Address',
      ),
      FormSectionStep(
        id: 'sbi_contact',
        order: 6,
        titleEn: 'MOBILE, PAN & AADHAAR',
        titleKn: 'ಮೊಬೈಲ್, ಪ್ಯಾನ್ ಮತ್ತು ಆಧಾರ್',
        instructionEn:
            'Write your active mobile number for SMS alerts plus PAN/Aadhaar.',
        instructionKn:
            'SMS ಸಂದೇಶಗಳಿಗಾಗಿ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ಮತ್ತು ಪ್ಯಾನ್/ಆಧಾರ್ ಸಂಖ್ಯೆ ಬರೆಯಿರಿ.',
        hintEn: 'Double-check all 10 digits of your phone number.',
        hintKn: '10 ಅಂಕಿಗಳ ಮೊಬೈಲ್ ಸಂಖ್ಯೆಯನ್ನು ಮತ್ತೊಮ್ಮೆ ಪರಿಶೀಲಿಸಿ.',
        exampleEn: '9845012345 · ABCDE1234F',
        exampleKn: '9845012345 · ABCDE1234F',
        placeholderEn: 'Mobile & PAN / Aadhaar',
        placeholderKn: 'ಮೊಬೈಲ್ ಮತ್ತು ಪ್ಯಾನ್ / ಆಧಾರ್',
        normalizedRect: Rect.fromLTRB(0.05, 0.76, 0.95, 0.86),
        keyboardType: TextInputType.phone,
        catalogueFieldLabel: 'Mobile number',
      ),
      FormSectionStep(
        id: 'sbi_sign',
        order: 7,
        titleEn: 'APPLICANT SIGNATURE',
        titleKn: 'ಅರ್ಜಿದಾರರ ಸಹಿ',
        instructionEn:
            'Review the filled details, paste passport photo if required, and sign.',
        instructionKn:
            'ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ, ಅಗತ್ಯವಿದ್ದರೆ ಫೋಟೋ ಅಂಟಿಸಿ ಮತ್ತು ಸಹಿ ಮಾಡಿ.',
        hintEn: 'Use the same signature you will use on cheques.',
        hintKn: 'ಚೆಕ್‌ಗಳಲ್ಲಿ ಬಳಸುವ ಅದೇ ಸಹಿಯನ್ನು ಮಾಡಿ.',
        exampleEn: 'Signed in blue/black pen',
        exampleKn: 'ನೀಲಿ/ಕಪ್ಪು ಶಾಯಿಯಲ್ಲಿ ಸಹಿ',
        placeholderEn: 'Nominee / Signature note',
        placeholderKn: 'ನಾಮಿನಿ / ಸಹಿ ಟಿಪ್ಪಣಿ',
        normalizedRect: Rect.fromLTRB(0.05, 0.88, 0.95, 0.97),
        catalogueFieldLabel: 'Nominee name',
      ),
    ],
  ),

  // 3. Karnataka Seva Sindhu Caste & Income Certificate Form (7 steps)
  FormTemplate(
    id: 'seva_sindhu_caste_income',
    nameEn: 'Karnataka Seva Sindhu Caste & Income Form',
    nameKn: 'ಸೇವಾ ಸಿಂಧು ಜಾತಿ ಮತ್ತು ಆದಾಯ ಪ್ರಮಾಣಪತ್ರ ಫಾರ್ಮ್',
    shortNameEn: 'Seva Sindhu Caste & Income',
    shortNameKn: 'ಸೇವಾ ಸಿಂಧು ಜಾತಿ/ಆದಾಯ',
    catalogueFormTitle: 'Seva Sindhu - Caste & Income Certificate',
    institutionKeywords: [
      'seva sindhu',
      'nadakacheri',
      'ಸೇವಾ ಸಿಂಧು',
      'ನಾಡಕಚೇರಿ',
    ],
    keywords: [
      'seva sindhu',
      'nadakacheri',
      'caste',
      'income certificate',
      'tahsildar',
      'karnataka',
      'ಸೇವಾ ಸಿಂಧು',
      'ಜಾತಿ',
      'ಆದಾಯ',
      'ನಾಡಕಚೇರಿ',
    ],
    steps: [
      FormSectionStep(
        id: 'ss_district',
        order: 1,
        titleEn: 'DISTRICT, TALUK & HOBLI',
        titleKn: 'ಜಿಲ್ಲೆ, ತಾಲ್ಲೂಕು ಮತ್ತು ಹೋಬಳಿ',
        instructionEn:
            'Write your Karnataka district, taluk, and hobli/village name.',
        instructionKn: 'ನಿಮ್ಮ ಜಿಲ್ಲೆ, ತಾಲ್ಲೂಕು ಮತ್ತು ಹೋಬಳಿ/ಗ್ರಾಮದ ಹೆಸರು ಬರೆಯಿರಿ.',
        hintEn: 'Write the same details shown on your ration card.',
        hintKn: 'ರೇಷನ್ ಕಾರ್ಡ್‌ನಲ್ಲಿರುವಂತೆಯೇ ಬರೆಯಿರಿ.',
        exampleEn: 'Tumakuru · Gubbi · Kasaba',
        exampleKn: 'ತುಮಕೂರು · ಗುಬ್ಬಿ · ಕಸಬಾ',
        placeholderEn: 'District, Taluk, Hobli',
        placeholderKn: 'ಜಿಲ್ಲೆ, ತಾಲ್ಲೂಕು, ಹೋಬಳಿ',
        normalizedRect: Rect.fromLTRB(0.05, 0.13, 0.95, 0.24),
        catalogueFieldLabel: 'District / Taluk',
      ),
      FormSectionStep(
        id: 'ss_name',
        order: 2,
        titleEn: "APPLICANT'S FULL NAME",
        titleKn: 'ಅರ್ಜಿದಾರರ ಪೂರ್ಣ ಹೆಸರು',
        instructionEn:
            'Write your full name exactly as printed on your Aadhaar card.',
        instructionKn:
            'ಆಧಾರ್ ಕಾರ್ಡ್‌ನಲ್ಲಿರುವಂತೆ ನಿಮ್ಮ ಪೂರ್ಣ ಹೆಸರನ್ನು ಬರೆಯಿರಿ.',
        hintEn: 'Avoid initials where full name is printed on Aadhaar.',
        hintKn: 'ಆಧಾರ್‌ನಲ್ಲಿ ಪೂರ್ಣ ಹೆಸರಿದ್ದರೆ ಅದನ್ನೇ ಬರೆಯಿರಿ.',
        exampleEn: 'MANJUNATH G',
        exampleKn: 'ಮಂಜುನಾಥ್ ಜಿ',
        placeholderEn: 'Applicant full name',
        placeholderKn: 'ಅರ್ಜಿದಾರರ ಪೂರ್ಣ ಹೆಸರು',
        normalizedRect: Rect.fromLTRB(0.05, 0.26, 0.95, 0.36),
        catalogueFieldLabel: 'Full name',
      ),
      FormSectionStep(
        id: 'ss_parent',
        order: 3,
        titleEn: 'FATHER / MOTHER / SPOUSE NAME',
        titleKn: 'ತಂದೆ / ತಾಯಿ / ಪತಿ-ಪತ್ನಿ ಹೆಸರು',
        instructionEn: 'Write your parent or spouse’s full name.',
        instructionKn: 'ನಿಮ್ಮ ಪೋಷಕರು ಅಥವಾ ಪತಿ/ಪತ್ನಿಯ ಪೂರ್ಣ ಹೆಸರನ್ನು ಬರೆಯಿರಿ.',
        hintEn: 'Used by Nadakacheri to verify family lineage.',
        hintKn: 'ಕುಟುಂಬ ಪರಿಶೀಲನೆಗೆ ನಾಡಕಚೇರಿ ಬಳಸುತ್ತದೆ.',
        exampleEn: 'GANGADHARAPPA',
        exampleKn: 'ಗಂಗಾಧರಪ್ಪ',
        placeholderEn: 'Father / Mother / Spouse name',
        placeholderKn: 'ತಂದೆ / ತಾಯಿ / ಪತಿ-ಪತ್ನಿ ಹೆಸರು',
        normalizedRect: Rect.fromLTRB(0.05, 0.38, 0.95, 0.48),
        catalogueFieldLabel: 'Father / spouse name',
      ),
      FormSectionStep(
        id: 'ss_caste',
        order: 4,
        titleEn: 'CATEGORY & CASTE / SUB-CASTE',
        titleKn: 'ಪ್ರವರ್ಗ ಮತ್ತು ಜಾತಿ / ಉಪಜಾತಿ',
        instructionEn:
            'Write the reservation category (SC/ST/Cat-1/2A/2B/3A/3B) and caste.',
        instructionKn:
            'ನಿಮ್ಮ ಮೀಸಲಾತಿ ಪ್ರವರ್ಗ (SC/ST/Cat-1/2A/2B/3A/3B) ಮತ್ತು ಜಾತಿ ಬರೆಯಿರಿ.',
        hintEn: 'Check your school LC or parent’s caste certificate.',
        hintKn: 'ಶಾಲಾ ದಾಖಲೆ ಅಥವಾ ಪೋಷಕರ ಜಾತಿ ಪ್ರಮಾಣಪತ್ರ ಪರಿಶೀಲಿಸಿ.',
        exampleEn: 'Category 2A · Kuruba',
        exampleKn: 'ಪ್ರವರ್ಗ 2A · ಕುರುಬ',
        placeholderEn: 'Category & Caste',
        placeholderKn: 'ಪ್ರವರ್ಗ ಮತ್ತು ಜಾತಿ',
        normalizedRect: Rect.fromLTRB(0.05, 0.50, 0.95, 0.61),
        catalogueFieldLabel: 'Caste / Category',
      ),
      FormSectionStep(
        id: 'ss_income',
        order: 5,
        titleEn: 'TOTAL ANNUAL FAMILY INCOME (₹)',
        titleKn: 'ಕುಟುಂಬದ ಒಟ್ಟು ವಾರ್ಷಿಕ ಆದಾಯ (₹)',
        instructionEn:
            'Enter the combined yearly income of all earning members in rupees.',
        instructionKn:
            'ಕುಟುಂಬದ ಎಲ್ಲಾ ದುಡಿಯುವ ಸದಸ್ಯರ ವಾರ್ಷಿಕ ಒಟ್ಟು ಆದಾಯವನ್ನು ರೂಪಾಯಿಗಳಲ್ಲಿ ಬರೆಯಿರಿ.',
        hintEn: 'Do not write monthly salary; multiply by 12 if needed.',
        hintKn: 'ತಿಂಗಳ ಸಂಬಳ ಬರೆಯಬೇಡಿ; ವಾರ್ಷಿಕ ಆದಾಯ ಬರೆಯಿರಿ.',
        exampleEn: '120000',
        exampleKn: '120000',
        placeholderEn: 'Annual income in ₹',
        placeholderKn: 'ವಾರ್ಷಿಕ ಆದಾಯ (₹)',
        normalizedRect: Rect.fromLTRB(0.05, 0.63, 0.95, 0.73),
        keyboardType: TextInputType.number,
        catalogueFieldLabel: 'Annual family income',
      ),
      FormSectionStep(
        id: 'ss_mobile',
        order: 6,
        titleEn: 'MOBILE, RATION CARD & AADHAAR',
        titleKn: 'ಮೊಬೈಲ್, ರೇಷನ್ ಕಾರ್ಡ್ ಮತ್ತು ಆಧಾರ್',
        instructionEn:
            'Write your mobile number for RD number SMS updates plus Ration Card/Aadhaar.',
        instructionKn:
            'RD ಸಂಖ್ಯೆ SMS ಗಾಗಿ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ಮತ್ತು ರೇಷನ್ ಕಾರ್ಡ್/ಆಧಾರ್ ಸಂಖ್ಯೆ ಬರೆಯಿರಿ.',
        hintEn: 'Keep the originals ready for Nadakacheri verification.',
        hintKn: 'ನಾಡಕಚೇರಿ ಪರಿಶೀಲನೆಗೆ ಮೂಲ ದಾಖಲೆಗಳನ್ನು ಸಿದ್ಧವಾಗಿಡಿ.',
        exampleEn: '9880112233',
        exampleKn: '9880112233',
        placeholderEn: 'Mobile & Ration / Aadhaar number',
        placeholderKn: 'ಮೊಬೈಲ್ ಮತ್ತು ರೇಷನ್ / ಆಧಾರ್ ಸಂಖ್ಯೆ',
        normalizedRect: Rect.fromLTRB(0.05, 0.75, 0.95, 0.85),
        keyboardType: TextInputType.phone,
        catalogueFieldLabel: 'Mobile number',
      ),
      FormSectionStep(
        id: 'ss_declaration',
        order: 7,
        titleEn: 'DECLARATION & SIGNATURE',
        titleKn: 'ಘೋಷಣೆ ಮತ್ತು ಸಹಿ',
        instructionEn:
            'Confirm all information is true, enter the date, and sign below.',
        instructionKn: 'ಎಲ್ಲಾ ವಿವರಗಳು ಸತ್ಯವೆಂದು ದೃಢಪಡಿಸಿ, ದಿನಾಂಕ ಬರೆದು ಸಹಿ ಮಾಡಿ.',
        hintEn: 'Submit at your nearest Nadakacheri / Seva Sindhu centre.',
        hintKn: 'ಹತ್ತಿರದ ನಾಡಕಚೇರಿ / ಸೇವಾ ಸಿಂಧು ಕೇಂದ್ರದಲ್ಲಿ ಸಲ್ಲಿಸಿ.',
        exampleEn: 'Signature of applicant',
        exampleKn: 'ಅರ್ಜಿದಾರರ ಸಹಿ',
        placeholderEn: 'Place / Date / Note',
        placeholderKn: 'ಸ್ಥಳ / ದಿನಾಂಕ / ಟಿಪ್ಪಣಿ',
        normalizedRect: Rect.fromLTRB(0.05, 0.87, 0.95, 0.97),
      ),
    ],
  ),
];

/// Builds sequential section boxes with smart field-aware guidance from
/// OCR output when no pre-mapped template matches the scanned form.
FormTemplate buildFallbackTemplateFromOcr(
  String ocrText, {
  String? detectedBankName,
}) {
  final rawLines = ocrText
      .split(RegExp(r'[\r\n]+'))
      .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((line) => line.length >= 4 && line.length <= 64)
      .where((line) => RegExp(r'[A-Za-z\u0C80-\u0CFF]{3,}').hasMatch(line))
      .toList();

  // Prioritize lines that look like actual form field labels first.
  final fieldKeywordPattern = RegExp(
    r'name|birth|dob|father|mother|spouse|husband|guardian|address|pin|zip|city|district|state|taluk|mobile|phone|tel|email|pan|aadhaar|aadhar|uid|nominee|branch|ifsc|account|signature|sign|gender|sex|marital|occupation|income|caste|category|ration|photo|date',
    caseSensitive: false,
  );

  final seen = <String>{};
  final prioritized = <String>[];
  final others = <String>[];

  for (final line in rawLines) {
    final key = line.toLowerCase();
    if (!seen.add(key)) continue;
    if (fieldKeywordPattern.hasMatch(line)) {
      prioritized.add(line);
    } else {
      others.add(line);
    }
  }

  final candidates = <String>[...prioritized, ...others].take(7).toList();

  if (candidates.isEmpty) {
    candidates.addAll([
      'Applicant Full Name',
      'Date of Birth & Gender',
      'Father / Spouse Name',
      'Address & PIN Code',
      'Mobile Number',
      'PAN / Aadhaar Number',
      'Nominee & Signature',
    ]);
  }

  final count = candidates.length;
  const topStart = 0.12;
  const usableHeight = 0.82;
  final bandHeight = usableHeight / count;
  const gap = 0.015;

  final steps = <FormSectionStep>[
    for (var i = 0; i < count; i++)
      _buildSmartStepFromLabel(
        index: i,
        rawLabel: candidates[i],
        normalizedRect: Rect.fromLTRB(
          0.06,
          topStart + i * bandHeight,
          0.94,
          (topStart + (i + 1) * bandHeight - gap).clamp(0.18, 0.96),
        ),
      ),
  ];

  final titleEn = detectedBankName != null
      ? '$detectedBankName Form (Auto-Mapped)'
      : 'Scanned Paper Form (Auto-Mapped)';
  final titleKn = detectedBankName != null
      ? '$detectedBankName ಫಾರ್ಮ್ (ಸ್ವಯಂ ಹಂತಗಳು)'
      : 'ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ ಫಾರ್ಮ್ (ಸ್ವಯಂ ಹಂತಗಳು)';
  final shortEn = detectedBankName != null
      ? '$detectedBankName Form'
      : 'Scanned Form';
  final shortKn = detectedBankName != null
      ? '$detectedBankName ಫಾರ್ಮ್'
      : 'ಸ್ಕ್ಯಾನ್ ಮಾಡಿದ ಫಾರ್ಮ್';

  return FormTemplate(
    id: 'auto_generated_scan',
    nameEn: titleEn,
    nameKn: titleKn,
    shortNameEn: shortEn,
    shortNameKn: shortKn,
    keywords: const [],
    steps: steps,
    isFallbackGenerated: true,
  );
}

FormSectionStep _buildSmartStepFromLabel({
  required int index,
  required String rawLabel,
  required Rect normalizedRect,
}) {
  final lower = rawLabel.toLowerCase();

  String instrEn =
      'Write the matching detail for "$rawLabel" inside the corresponding box on your form.';
  String instrKn =
      '"$rawLabel" ವಿಭಾಗಕ್ಕೆ ಸಂಬಂಧಿಸಿದ ವಿವರವನ್ನು ನಿಮ್ಮ ಫಾರ್ಮ್‌ನ ಸರಿಯಾದ ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಬರೆಯಿರಿ.';
  String hintEn =
      'Positions are approximate on auto-mapped forms — double-check the printed heading on your paper.';
  String hintKn =
      'ಸ್ವಯಂ ಗುರುತಿಸಿದ ಬಾಕ್ಸ್ ಸ್ಥಾನ ಅಂದಾಜಾಗಿದೆ — ಕಾಗದದ ಫಾರ್ಮ್‌ನಲ್ಲಿರುವ ಶೀರ್ಷಿಕೆಯನ್ನು ಪರಿಶೀಲಿಸಿ.';
  String exEn = 'Matches your ID proof';
  String exKn = 'ಗುರುತಿನ ಚೀಟಿಯಂತೆ ಬರೆಯಿರಿ';
  String phEn = 'Enter detail for $rawLabel';
  String phKn = '$rawLabel ವಿವರ ನಮೂದಿಸಿ';
  TextInputType keyboard = TextInputType.text;
  String? catalogueLabel;

  if (lower.contains('aadhaar') || lower.contains('aadhar') || lower.contains('uid')) {
    instrEn = 'Write your 12-digit Aadhaar number in the boxes (if requested).';
    instrKn = 'ಕೇಳಿದಲ್ಲಿ ನಿಮ್ಮ 12-ಅಂಕಿಯ ಆಧಾರ್ ಸಂಖ್ಯೆಯನ್ನು ಬರೆಯಿರಿ.';
    hintEn = 'Copy carefully from your Aadhaar card.';
    hintKn = 'ನಿಮ್ಮ ಆಧಾರ್ ಕಾರ್ಡ್‌ನಲ್ಲಿರುವಂತೆ ಸರಿಯಾಗಿ ಬರೆಯಿರಿ.';
    exEn = '2345 6789 0123';
    exKn = '2345 6789 0123';
    phEn = '12-digit Aadhaar number';
    phKn = '12-ಅಂಕಿಯ ಆಧಾರ್ ಸಂಖ್ಯೆ';
    keyboard = TextInputType.number;
  } else if (lower.contains('pan')) {
    instrEn = 'Write your 10-character PAN card number in CAPITAL LETTERS.';
    instrKn = 'ನಿಮ್ಮ 10-ಅಕ್ಷರಗಳ ಪ್ಯಾನ್ ಸಂಖ್ಯೆಯನ್ನು ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಬರೆಯಿರಿ.';
    hintEn = 'Format: 5 letters, 4 digits, 1 letter.';
    hintKn = 'ಮಾದರಿ: 5 ಅಕ್ಷರಗಳು, 4 ಅಂಕಿಗಳು, 1 ಅಕ್ಷರ.';
    exEn = 'ABCDE1234F';
    exKn = 'ABCDE1234F';
    phEn = 'PAN number (e.g. ABCDE1234F)';
    phKn = 'ಪ್ಯಾನ್ ಸಂಖ್ಯೆ (ಉದಾ: ABCDE1234F)';
  } else if (lower.contains('birth') || lower.contains('dob')) {
    instrEn = 'Write your date of birth in DD/MM/YYYY format as on Aadhaar/PAN.';
    instrKn = 'ಆಧಾರ್/ಪ್ಯಾನ್‌ನಲ್ಲಿರುವಂತೆ ಹುಟ್ಟಿದ ದಿನಾಂಕವನ್ನು DD/MM/YYYY ಮಾದರಿಯಲ್ಲಿ ಬರೆಯಿರಿ.';
    hintEn = 'Write one digit per box.';
    hintKn = 'ಪ್ರತಿ ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಒಂದು ಅಂಕಿ ಬರೆಯಿರಿ.';
    exEn = '15/08/1992';
    exKn = '15/08/1992';
    phEn = 'DD/MM/YYYY';
    phKn = 'DD/MM/YYYY';
    keyboard = TextInputType.datetime;
    catalogueLabel = 'Date of birth';
  } else if (lower.contains('mobile') || lower.contains('phone') || lower.contains('tel')) {
    instrEn = 'Enter your active 10-digit mobile number for bank SMS/alerts.';
    instrKn = 'SMS ಸಂದೇಶಗಳಿಗಾಗಿ ನಿಮ್ಮ 10-ಅಂಕಿಯ ಮೊಬೈಲ್ ಸಂಖ್ಯೆಯನ್ನು ಬರೆಯಿರಿ.';
    hintEn = 'Never write OTP, ATM PIN, or passwords on any form.';
    hintKn = 'ಫಾರ್ಮ್‌ನಲ್ಲಿ OTP, ATM PIN ಅಥವಾ ಪಾಸ್‌ವರ್ಡ್ ಬರೆಯಬೇಡಿ.';
    exEn = '9876543210';
    exKn = '9876543210';
    phEn = '10-digit mobile number';
    phKn = '10-ಅಂಕಿಯ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ';
    keyboard = TextInputType.phone;
    catalogueLabel = 'Mobile number';
  } else if (lower.contains('email')) {
    instrEn = 'Write your email address clearly in lowercase letters.';
    instrKn = 'ನಿಮ್ಮ ಇಮೇಲ್ ವಿಳಾಸವನ್ನು ಸ್ಪಷ್ಟವಾಗಿ ಬರೆಯಿರಿ.';
    hintEn = 'Double-check spelling after the @ symbol.';
    hintKn = '@ ಚಿಹ್ನೆಯ ನಂತರದ ಅಕ್ಷರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';
    exEn = 'name@example.com';
    exKn = 'name@example.com';
    phEn = 'Email address';
    phKn = 'ಇಮೇಲ್ ವಿಳಾಸ';
    keyboard = TextInputType.emailAddress;
  } else if (lower.contains('address') || lower.contains('pin')) {
    instrEn = 'Write your house number, street, city/village, district, and 6-digit PIN code.';
    instrKn = 'ಮನೆ ಸಂಖ್ಯೆ, ಬೀದಿ, ಊರು/ನಗರ, ಜಿಲ್ಲೆ ಮತ್ತು 6-ಅಂಕಿಯ ಪಿನ್ ಕೋಡ್ ಬರೆಯಿರಿ.';
    hintEn = 'Match your attached address proof (Aadhaar/Voter ID).';
    hintKn = 'ಲಗತ್ತಿಸಿದ ವಿಳಾಸ ಪುರಾವೆಯೊಂದಿಗೆ ಹೊಂದಿಕೆಯಾಗಬೇಕು.';
    exEn = 'No. 14, 2nd Cross, Bengaluru - 560001';
    exKn = 'ನಂ. 14, 2ನೇ ಕ್ರಾಸ್, ಬೆಂಗಳೂರು - 560001';
    phEn = 'Full address with PIN code';
    phKn = 'ಪಿನ್ ಕೋಡ್ ಸಹಿತ ವಿಳಾಸ';
    catalogueLabel = 'Address';
  } else if (lower.contains('father') || lower.contains('mother') || lower.contains('spouse') || lower.contains('guardian') || lower.contains('husband')) {
    instrEn = 'Write your father’s, mother’s, spouse’s, or guardian’s full name.';
    instrKn = 'ನಿಮ್ಮ ತಂದೆ, ತಾಯಿ, ಪತಿ/ಪತ್ನಿ ಅಥವಾ ಪೋಷಕರ ಪೂರ್ಣ ಹೆಸರನ್ನು ಬರೆಯಿರಿ.';
    hintEn = 'Use BLOCK LETTERS without Mr./Mrs./Ms.';
    hintKn = 'ಶ್ರೀ/ಶ್ರೀಮತಿ ಬಳಸದೆ ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಬರೆಯಿರಿ.';
    exEn = 'KRISHNAPPA R';
    exKn = 'ಕೃಷ್ಣಪ್ಪ ಆರ್';
    phEn = 'Father / Spouse / Guardian name';
    phKn = 'ತಂದೆ / ಪೋಷಕರ ಹೆಸರು';
    catalogueLabel = 'Father / spouse name';
  } else if (lower.contains('nominee')) {
    instrEn = 'Write your nominee’s full name and relationship with you.';
    instrKn = 'ನಾಮಿನಿಯ ಪೂರ್ಣ ಹೆಸರು ಮತ್ತು ನಿಮ್ಮೊಂದಿಗಿನ ಸಂಬಂಧವನ್ನು ಬರೆಯಿರಿ.';
    hintEn = 'If the nominee is a minor, also fill guardian details.';
    hintKn = 'ನಾಮಿನಿ ಅಪ್ರಾಪ್ತರಾಗಿದ್ದರೆ ಪೋಷಕರ ವಿವರಗಳನ್ನೂ ಬರೆಯಿರಿ.';
    exEn = 'SAVITHA R (Spouse)';
    exKn = 'ಸವಿತಾ ಆರ್ (ಪತ್ನಿ)';
    phEn = 'Nominee name (Relationship)';
    phKn = 'ನಾಮಿನಿಯ ಹೆಸರು (ಸಂಬಂಧ)';
    catalogueLabel = 'Nominee name';
  } else if (lower.contains('branch') || lower.contains('ifsc')) {
    instrEn = 'Write the bank branch name (and IFSC/branch code if known).';
    instrKn = 'ಬ್ಯಾಂಕ್ ಶಾಖೆಯ ಹೆಸರು (ಮತ್ತು ತಿಳಿದಿದ್ದರೆ IFSC/ಶಾಖೆ ಕೋಡ್) ಬರೆಯಿರಿ.';
    hintEn = 'Ask the bank desk if you are unsure of the branch code.';
    hintKn = 'ಶಾಖೆ ಕೋಡ್ ತಿಳಿಯದಿದ್ದರೆ ಬ್ಯಾಂಕ್ ಸಿಬ್ಬಂದಿಯನ್ನು ಕೇಳಿ.';
    exEn = 'Indiranagar Branch';
    exKn = 'ಇಂದಿರಾನಗರ ಶಾಖೆ';
    phEn = 'Branch name / IFSC';
    phKn = 'ಶಾಖೆಯ ಹೆಸರು / IFSC';
    catalogueLabel = 'Branch / IFSC';
  } else if (lower.contains('signature') || lower.contains('sign')) {
    instrEn = 'Sign inside the dotted signature box using blue or black ink.';
    instrKn = 'ನೀಲಿ ಅಥವಾ ಕಪ್ಪು ಶಾಯಿಯಲ್ಲಿ ಸಹಿ ಬಾಕ್ಸ್‌ನ ಒಳಗೆ ಸಹಿ ಮಾಡಿ.';
    hintEn = 'Do not cross the border line of the box.';
    hintKn = 'ಬಾಕ್ಸ್ ಗಡಿಯನ್ನು ದಾಟಬೇಡಿ.';
    exEn = 'Signature in blue/black pen';
    exKn = 'ನೀಲಿ/ಕಪ್ಪು ಶಾಯಿಯಲ್ಲಿ ಸಹಿ';
    phEn = 'Signature note (optional)';
    phKn = 'ಸಹಿ ಟಿಪ್ಪಣಿ (ಐಚ್ಛಿಕ)';
  } else if (lower.contains('name')) {
    instrEn = 'Write your full name in BLOCK LETTERS matching your Aadhaar/PAN.';
    instrKn = 'ಆಧಾರ್/ಪ್ಯಾನ್‌ನಲ್ಲಿರುವಂತೆ ನಿಮ್ಮ ಪೂರ್ಣ ಹೆಸರನ್ನು ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಬರೆಯಿರಿ.';
    hintEn = 'Do not use prefixes like Mr./Ms./Mrs.';
    hintKn = 'ಶ್ರೀ/ಶ್ರೀಮತಿ ಮುಂತಾದ ಪೂರ್ವಪದಗಳನ್ನು ಬಳಸಬೇಡಿ.';
    exEn = 'RAMESH K';
    exKn = 'ರಮೇಶ್ ಕೆ';
    phEn = 'FULL NAME IN BLOCK LETTERS';
    phKn = 'ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ ಪೂರ್ಣ ಹೆಸರು';
    catalogueLabel = 'Full name';
  } else if (lower.contains('income')) {
    instrEn = 'Enter total annual family income in rupees.';
    instrKn = 'ಕುಟುಂಬದ ಒಟ್ಟು ವಾರ್ಷಿಕ ಆದಾಯವನ್ನು ರೂಪಾಯಿಗಳಲ್ಲಿ ಬರೆಯಿರಿ.';
    hintEn = 'Write yearly income, not monthly salary.';
    hintKn = 'ತಿಂಗಳ ಸಂಬಳವಲ್ಲ, ವಾರ್ಷಿಕ ಆದಾಯ ಬರೆಯಿರಿ.';
    exEn = '120000';
    exKn = '120000';
    phEn = 'Annual income in ₹';
    phKn = 'ವಾರ್ಷಿಕ ಆದಾಯ (₹)';
    keyboard = TextInputType.number;
  }

  return FormSectionStep(
    id: 'auto_step_${index + 1}',
    order: index + 1,
    titleEn: rawLabel.toUpperCase(),
    titleKn: rawLabel,
    instructionEn: instrEn,
    instructionKn: instrKn,
    hintEn: hintEn,
    hintKn: hintKn,
    exampleEn: exEn,
    exampleKn: exKn,
    placeholderEn: phEn,
    placeholderKn: phKn,
    normalizedRect: normalizedRect,
    keyboardType: keyboard,
    catalogueFieldLabel: catalogueLabel,
  );
}
