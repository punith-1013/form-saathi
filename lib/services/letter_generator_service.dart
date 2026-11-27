import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';

/// Generates formal, standard application and request letters in English and Kannada
/// incorporating all applicant details and document enclosures.
class LetterGeneratorService {
  /// Generates the complete formal letter text.
  static String generateLetter({
    required FormCatalogueItem form,
    required Map<String, String> answers,
    required String language,
  }) {
    final isKn = language == 'kn';
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    final name = answers['Full name'] ??
        answers['Applicant full name'] ??
        answers['Account holder name'] ??
        (isKn ? '[ಅರ್ಜಿದಾರರ ಹೆಸರು]' : '[Applicant Name]');

    final phone = answers['Mobile number'] ??
        answers['Depositor contact number'] ??
        '';

    final branch = answers['Bank and branch'] ?? '';

    if (isKn) {
      final recipient = form.isPublicService
          ? 'ತಹಸೀಲ್ದಾರ್ / ಕಂದಾಯ ಅಧಿಕಾರಿಗಳು,\nನಾಡಕಚೇರಿ / ಸೇವಾ ಸಿಂಧು ಕೇಂದ್ರ,\nಕರ್ನಾಟಕ ಸರಕಾರ.'
          : 'ಶಾಖಾ ವ್ಯವಸ್ಥಾಪಕರು,\n${branch.isNotEmpty ? branch : 'ಬ್ಯಾಂಕ್ ಶಾಖೆ'}.';

      final buffer = StringBuffer();
      buffer.writeln('ದಿನಾಂಕ: $dateStr\n');
      buffer.writeln('ಗೆ,');
      buffer.writeln(recipient);
      buffer.writeln('\nವಿಷಯ: ${t(form.title)} ಕುರಿತು ಮನವಿ ಪತ್ರ.\n');
      buffer.writeln('ಗೌರವಾನ್ವಿತ ಮಹಾಶಯರೇ / ಮಹನೀಯರೇ,');
      buffer.writeln(
          'ನಾನು, $name, ಈ ಮೂಲಕ ${t(form.title)} ಗಾಗಿ ನನ್ನ ಅರ್ಜಿಯನ್ನು ಸಲ್ಲಿಸುತ್ತಿದ್ದೇನೆ.');
      buffer.writeln('ನನ್ನ ಸಂಬಂಧಿತ ವಿವರಗಳು ಕೆಳಗಿನಂತಿವೆ:\n');

      for (final field in form.fields) {
        final val = answers[field.label];
        if (val != null && val.trim().isNotEmpty) {
          buffer.writeln('• ${t(field.label)}: $val');
        }
      }

      buffer.writeln(
          '\nಮೇಲ್ಕಂಡ ಎಲ್ಲಾ ವಿವರಗಳು ಸತ್ಯವಾಗಿದ್ದು, ಅಗತ್ಯವಿರುವ ಮೂಲ ದಾಖಲೆಗಳನ್ನು ಪರಿಶೀಲನೆಗಾಗಿ ಲಗತ್ತಿಸಲಾಗಿದೆ.');
      buffer.writeln(
          'ದಯವಿಟ್ಟು ನನ್ನ ಅರ್ಜಿಯನ್ನು ಪರಿಶೀಲಿಸಿ, ಶೀಘ್ರವಾಗಿ ಮುಂದಿನ ಕ್ರಮ ಕೈಗೊಳ್ಳಬೇಕಾಗಿ ವಿನಂತಿಸುತ್ತೇನೆ.\n');
      buffer.writeln('ಧನ್ಯವಾದಗಳೊಂದಿಗೆ,\n');
      buffer.writeln('ತಮ್ಮ ವಿಶ್ವಾಸಿ,');
      buffer.writeln(name);
      if (phone.isNotEmpty) buffer.writeln('ಮೊಬೈಲ್: $phone');

      buffer.writeln('\nಲಗತ್ತುಗಳು:');
      for (final doc in form.documents) {
        buffer.writeln('• ${t(doc.name)} (${t(doc.copy)})');
      }

      return buffer.toString();
    } else {
      final recipient = form.isPublicService
          ? 'The Tahsildar / Revenue Officer,\nNadakacheri / Seva Sindhu Center,\nGovernment of Karnataka.'
          : 'The Branch Manager,\n${branch.isNotEmpty ? branch : 'Bank Branch'}.';

      final buffer = StringBuffer();
      buffer.writeln('Date: $dateStr\n');
      buffer.writeln('To,');
      buffer.writeln(recipient);
      buffer.writeln('\nSubject: Formal Application for ${form.title}\n');
      buffer.writeln('Respected Sir / Madam,');
      buffer.writeln(
          'I am submitting this formal request application regarding "${form.title}".');
      buffer.writeln(
          'My applicant information and required details are provided below:\n');

      for (final field in form.fields) {
        final val = answers[field.label];
        if (val != null && val.trim().isNotEmpty) {
          buffer.writeln('• ${field.label}: $val');
        }
      }

      buffer.writeln(
          '\nI hereby declare that the information provided above is true and accurate to the best of my knowledge.');
      buffer.writeln('Kindly process my request at the earliest convenience.\n');
      buffer.writeln('Thanking you,\n');
      buffer.writeln('Yours faithfully,');
      buffer.writeln(name);
      if (phone.isNotEmpty) buffer.writeln('Contact Phone: $phone');

      buffer.writeln('\nEnclosures:');
      for (final doc in form.documents) {
        buffer.writeln('• ${doc.name} (${doc.copy})');
      }

      return buffer.toString();
    }
  }
}
