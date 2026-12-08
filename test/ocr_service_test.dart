import 'package:flutter_test/flutter_test.dart';
import 'package:form_saathi/data/form_catalogue_data.dart';
import 'package:form_saathi/models/form_catalogue_model.dart';
import 'package:form_saathi/services/ocr_service.dart';

void main() {
  group('FormSaathi OCR text handling', () {
    test('recognizes common English bank form labels', () {
      final labels = OcrService.extractBankFormFieldLabels('''
1. Account holder name: __________________
2. Account number: _______________________
3. Amount (Rs.): __________________________
4. Signature: _____________________________
''');

      expect(labels, contains('Account holder name'));
      expect(labels, contains('Account number'));
      expect(labels, contains('Amount (Rs.)'));
      expect(labels, contains('Signature'));
    });

    test('recognizes Kannada bank form labels', () {
      final labels = OcrService.extractBankFormFieldLabels('''
ಹೆಸರು: ____________________
ವಿಳಾಸ: ____________________
ಮೊತ್ತ: _____________________
ಸಹಿ: ______________________
''');

      expect(labels, contains('ಹೆಸರು'));
      expect(labels, contains('ವಿಳಾಸ'));
      expect(labels, contains('ಮೊತ್ತ'));
      expect(labels, contains('ಸಹಿ'));
    });

    test('extracts name and mobile values from labeled text', () {
      final values = OcrService.extractStructuredFields('''
Name: Asha Kumar
Mobile: 9876543210
''');

      expect(values['Full name'], 'Asha Kumar');
      expect(values['Mobile number'], '9876543210');
    });

    test('extracts English same-line and next-line fields including address', () {
      final values = OcrService.extractStructuredFields('''
Applicant name:
Ravi Sharma
DOB: 15-08-1992
Phone number: +91 98450 12345
Address:
No. 14, 2nd Cross
Indiranagar, Bengaluru
PIN code: 560038
Aadhaar No: 2345 6789 0123
PAN: ABCDE1234F
''');

      expect(values['Full name'], 'Ravi Sharma');
      expect(values['Date of birth'], '15/08/1992');
      expect(values['Mobile number'], '9845012345');
      expect(
        values['Current address'],
        'No. 14, 2nd Cross, Indiranagar, Bengaluru',
      );
      expect(values['PIN code'], '560038');
      expect(values['Aadhaar number'], '234567890123');
      expect(values['PAN card number'], 'ABCDE1234F');
    });

    test('extracts Kannada labeled fields on same and next line', () {
      final values = OcrService.extractStructuredFields('''
ಅರ್ಜಿದಾರರ ಹೆಸರು: ಕಾವ್ಯಾ ರಾವ್
ಜನ್ಮ ದಿನಾಂಕ: 04/11/1996
ಮೊಬೈಲ್ ಸಂಖ್ಯೆ:
9880011223
ವಿಳಾಸ:
ಮನೆ ನಂ 8, ಜಯನಗರ, ಮೈಸೂರು
ಪಿನ್ ಕೋಡ್: 570014
ಆಧಾರ್ ಸಂಖ್ಯೆ: 3456-7890-1234
''');

      expect(values['Full name'], 'ಕಾವ್ಯಾ ರಾವ್');
      expect(values['Date of birth'], '04/11/1996');
      expect(values['Mobile number'], '9880011223');
      expect(values['Current address'], 'ಮನೆ ನಂ 8, ಜಯನಗರ, ಮೈಸೂರು');
      expect(values['PIN code'], '570014');
      expect(values['Aadhaar number'], '345678901234');
    });

    test('matches extracted values to form fields without filling nominee or old fields', () {
      final savingsForm = formCatalogueList.firstWhere(
        (f) => f.id == 'bank_savings_account',
      );
      final extracted = OcrService.extractStructuredFields('''
Full Name: Asha Kumar
Date of birth: 15/08/1995
Mobile: 9876543210
Address: 12 MG Road, Bengaluru
PIN: 560001
PAN: ABCDE1234F
Aadhaar: 1234 5678 9012
''');

      final matched = OcrService.matchExtractedFields(
        savingsForm.fields,
        extracted,
      );

      expect(matched['Full name'], 'Asha Kumar');
      expect(matched['Date of birth'], '15/08/1995');
      expect(matched['Mobile number'], '9876543210');
      expect(matched['Current address'], '12 MG Road, Bengaluru');
      expect(matched['PIN code'], '560001');
      expect(matched['PAN card number'], 'ABCDE1234F');
      expect(matched['Aadhaar number'], '123456789012');
      // Must NOT fill nominee or unrelated fields
      expect(matched.containsKey('Nominee full name'), isFalse);
      expect(matched.containsKey('Bank and branch'), isFalse);
      expect(matched.containsKey('Account type requested'), isFalse);
    });

    test('matches extracted values to dynamically generated bank form questions', () {
      const dynamicBankFields = [
        FormFieldItem(label: 'Customer Name', help: '', hint: ''),
        FormFieldItem(label: 'Phone No', help: '', hint: ''),
        FormFieldItem(label: 'D.O.B.', help: '', hint: ''),
        FormFieldItem(label: 'Residential Address', help: '', hint: ''),
        FormFieldItem(label: 'Account number', help: '', hint: ''),
      ];
      final extracted = OcrService.extractStructuredFields('''
Name: Suresh Babu
Mobile: 9845098450
DOB: 01/02/1990
Address: 45 Main Road, Mysuru
''');

      final matched = OcrService.matchExtractedFields(
        dynamicBankFields,
        extracted,
      );

      expect(matched['Customer Name'], 'Suresh Babu');
      expect(matched['Phone No'], '9845098450');
      expect(matched['D.O.B.'], '01/02/1990');
      expect(matched['Residential Address'], '45 Main Road, Mysuru');
      // Account number was not in OCR text so must not be guessed
      expect(matched.containsKey('Account number'), isFalse);
    });
  });
}
