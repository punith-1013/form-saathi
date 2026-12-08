import 'package:flutter_test/flutter_test.dart';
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
  });
}
