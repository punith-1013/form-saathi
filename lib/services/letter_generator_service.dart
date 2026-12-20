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

    final name =
        answers['Full name'] ??
        answers['Applicant full name'] ??
        answers['Account holder name'] ??
        (isKn ? '[ಅರ್ಜಿದಾರರ ಹೆಸರು]' : '[Applicant Name]');

    final phone =
        answers['Mobile number'] ?? answers['Depositor contact number'] ?? '';

    final branch = answers['Bank and branch'] ?? '';

    if (isKn) {
      final recipient = form.isPublicService
          ? 'ತಹಸೀಲ್ದಾರ್ / ಕಂದಾಯ ಅಧಿಕಾರಿಗಳು,\nನಾಡಕಚೇರಿ / ಸೇವಾ ಸಿಂಧು ಕೇಂದ್ರ,\nಕರ್ನಾಟಕ ಸರಕಾರ.'
          : 'ಶಾಖಾ ವ್ಯವಸ್ಥಾಪಕರು,\n${branch.isNotEmpty ? branch : 'ಬ್ಯಾಂಕ್ ಶಾಖೆ'}.';

      final buffer = StringBuffer();
      buffer.writeln('ದಿನಾಂಕ: $dateStr\n');
      buffer.writeln('ಗೆ,');
      buffer.writeln(recipient);
      buffer.writeln('\nವಿಷಯ: ${_subject(form, isKn: true)}.\n');
      buffer.writeln('ಗೌರವಾನ್ವಿತ ಮಹಾಶಯರೇ / ಮಹನೀಯರೇ,');
      buffer.writeln(_requestText(form, answers, isKn: true));
      buffer.writeln('ನನ್ನ ಸಂಬಂಧಿತ ವಿವರಗಳು ಕೆಳಗಿನಂತಿವೆ:\n');

      for (final field in form.fields) {
        final val = answers[field.label];
        if (val != null && val.trim().isNotEmpty) {
          buffer.writeln('• ${t(field.label)}: $val');
        }
      }

      buffer.writeln(
        '\nಮೇಲ್ಕಂಡ ಎಲ್ಲಾ ವಿವರಗಳು ಸತ್ಯವಾಗಿದ್ದು, ಅಗತ್ಯವಿರುವ ಮೂಲ ದಾಖಲೆಗಳನ್ನು ಪರಿಶೀಲನೆಗಾಗಿ ಲಗತ್ತಿಸಲಾಗಿದೆ.',
      );
      buffer.writeln(
        'ದಯವಿಟ್ಟು ನನ್ನ ಅರ್ಜಿಯನ್ನು ಪರಿಶೀಲಿಸಿ, ಶೀಘ್ರವಾಗಿ ಮುಂದಿನ ಕ್ರಮ ಕೈಗೊಳ್ಳಬೇಕಾಗಿ ವಿನಂತಿಸುತ್ತೇನೆ.\n',
      );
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
      buffer.writeln('\nSubject: ${_subject(form, isKn: false)}\n');
      buffer.writeln('Respected Sir / Madam,');
      buffer.writeln(_requestText(form, answers, isKn: false));
      buffer.writeln(
        'My applicant information and required details are provided below:\n',
      );

      for (final field in form.fields) {
        final val = answers[field.label];
        if (val != null && val.trim().isNotEmpty) {
          buffer.writeln('• ${field.label}: $val');
        }
      }

      buffer.writeln(
        '\nI hereby declare that the information provided above is true and accurate to the best of my knowledge.',
      );
      buffer.writeln(
        'Kindly process my request at the earliest convenience.\n',
      );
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

  static String _subject(FormCatalogueItem form, {required bool isKn}) {
    const english = <String, String>{
      'bank_savings_account': 'Request to open a savings account',
      'deposit_cash': 'Cash deposit details',
      'withdraw_cash': 'Request to withdraw cash',
      'neft_rtgs_transfer': 'NEFT / RTGS fund transfer request',
      'apply_personal_loan': 'Application for a personal loan',
      'apply_credit_card': 'Application for a credit card',
      'request_cheque_book': 'Request for a cheque book',
      'update_mobile_number': 'Request to update registered mobile number',
      'update_address': 'Request to update address in bank records',
      'open_fixed_deposit': 'Request to open a fixed deposit',
      'close_bank_account': 'Request to close a bank account',
      'karnataka_seva_sindhu_income_caste':
          'Application for Caste and Income Certificate',
    };
    const kannada = <String, String>{
      'bank_savings_account': 'ಉಳಿತಾಯ ಖಾತೆ ತೆರೆಯಲು ವಿನಂತಿ',
      'deposit_cash': 'ನಗದು ಠೇವಣಿ ವಿವರಗಳು',
      'withdraw_cash': 'ನಗದು ಹಿಂಪಡೆಯಲು ವಿನಂತಿ',
      'neft_rtgs_transfer': 'NEFT / RTGS ಹಣ ವರ್ಗಾವಣೆ ವಿನಂತಿ',
      'apply_personal_loan': 'ವೈಯಕ್ತಿಕ ಸಾಲಕ್ಕಾಗಿ ಅರ್ಜಿ',
      'apply_credit_card': 'ಕ್ರೆಡಿಟ್ ಕಾರ್ಡ್‌ಗಾಗಿ ಅರ್ಜಿ',
      'request_cheque_book': 'ಚೆಕ್ ಪುಸ್ತಕಕ್ಕಾಗಿ ವಿನಂತಿ',
      'update_mobile_number': 'ನೋಂದಾಯಿತ ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ಬದಲಾವಣೆಗೆ ವಿನಂತಿ',
      'update_address': 'ಬ್ಯಾಂಕ್ ದಾಖಲೆಗಳಲ್ಲಿನ ವಿಳಾಸ ಬದಲಾವಣೆಗೆ ವಿನಂತಿ',
      'open_fixed_deposit': 'ಸ್ಥಿರ ಠೇವಣಿ ತೆರೆಯಲು ವಿನಂತಿ',
      'close_bank_account': 'ಬ್ಯಾಂಕ್ ಖಾತೆ ಮುಚ್ಚಲು ವಿನಂತಿ',
      'karnataka_seva_sindhu_income_caste':
          'ಜಾತಿ ಮತ್ತು ಆದಾಯ ಪ್ರಮಾಣಪತ್ರಕ್ಕಾಗಿ ಅರ್ಜಿ',
    };
    final subjects = isKn ? kannada : english;
    return subjects[form.id] ??
        (isKn
            ? '${t(form.title)} ಕುರಿತು ಮನವಿ'
            : 'Request regarding ${form.title}');
  }

  static String _requestText(
    FormCatalogueItem form,
    Map<String, String> answers, {
    required bool isKn,
  }) {
    String value(String key, String fallback) {
      final answer = answers[key]?.trim() ?? '';
      return answer.isEmpty ? fallback : answer;
    }

    if (isKn) {
      switch (form.id) {
        case 'bank_savings_account':
          return 'ನಾನು ${value('Account type requested', 'ಉಳಿತಾಯ ಖಾತೆ')} ತೆರೆಯಲು ಮಾರ್ಗದರ್ಶನ ಕೋರುತ್ತೇನೆ. ಬ್ಯಾಂಕ್ ಪರಿಶೀಲನೆ ಮತ್ತು ಅಗತ್ಯ KYC ಹಂತಗಳನ್ನು ಪೂರ್ಣಗೊಳಿಸುತ್ತೇನೆ.';
        case 'deposit_cash':
          return 'ಸೂಚಿಸಿರುವ ಮೊತ್ತವನ್ನು ಆಯ್ಕೆಮಾಡಿದ ಖಾತೆಗೆ ಠೇವಣಿ ಮಾಡಲು ಉದ್ದೇಶಿಸಿದ್ದೇನೆ. ಖಾತೆ ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ, ಠೇವಣಿ ವಿಧಾನ ಮತ್ತು ರಸೀದಿ ನೀಡಬೇಕಾಗಿ ಕೋರುತ್ತೇನೆ. ಈ ಕರಡು ಅಧಿಕೃತ ಠೇವಣಿ ಚೀಟಿಗೆ ಬದಲಿಯಲ್ಲ.';
        case 'withdraw_cash':
          return '${value('Withdrawal amount', 'ಸೂಚಿಸಿರುವ ಮೊತ್ತ')} ಮೊತ್ತವನ್ನು ${value('Withdrawal method', 'ಶಾಖೆ ಅನುಮತಿಸುವ ವಿಧಾನ')} ಮೂಲಕ ಹಿಂಪಡೆಯಲು ಕೋರುತ್ತೇನೆ. ಬ್ಯಾಂಕ್ ಪ್ರಕ್ರಿಯೆಯಂತೆ ಪರಿಶೀಲಿಸಿ; ಅಧಿಕೃತ ಚೀಟಿ ಅಥವಾ ಚೆಕ್ ಅನ್ನು ಶಾಖೆಯಲ್ಲಿ ಪೂರ್ಣಗೊಳಿಸುತ್ತೇನೆ.';
        case 'neft_rtgs_transfer':
          return '${value('Transfer amount (INR)', 'ಸೂಚಿಸಿರುವ ಮೊತ್ತ')} ಮೊತ್ತವನ್ನು ${value('Beneficiary full name', 'ಫಲಾನುಭವಿಯ ಹೆಸರು')} ಅವರಿಗೆ ವರ್ಗಾಯಿಸಲು ಕೋರುತ್ತೇನೆ. ಫಲಾನುಭವಿಯ ಖಾತೆ ಮತ್ತು IFSC ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿದ ನಂತರವೇ ಅಧಿಕೃತ ಬ್ಯಾಂಕ್ ಸೂಚನೆಗೆ ಸಹಿ ಮಾಡುತ್ತೇನೆ.';
        case 'apply_personal_loan':
          return '${value('Loan purpose', 'ನಮೂದಿಸಿದ ಉದ್ದೇಶ')}ಕ್ಕಾಗಿ ${value('Loan amount requested', 'ಸೂಚಿಸಿರುವ ಮೊತ್ತ')} ವೈಯಕ್ತಿಕ ಸಾಲದ ಅರ್ಜಿಯನ್ನು ಪರಿಗಣಿಸಿ. ಅರ್ಹತೆ ಮತ್ತು ಷರತ್ತುಗಳನ್ನು ಬ್ಯಾಂಕ್ ನಿರ್ಧರಿಸುತ್ತದೆ ಎಂಬುದು ನನಗೆ ತಿಳಿದಿದೆ.';
        case 'apply_credit_card':
          return '${value('Card type requested', 'ಕ್ರೆಡಿಟ್ ಕಾರ್ಡ್')} ಅರ್ಜಿಯನ್ನು ಪರಿಶೀಲಿಸಿ. ಅನುಮೋದನೆ, ಮಿತಿ, ಶುಲ್ಕ ಮತ್ತು ಷರತ್ತುಗಳು ಬ್ಯಾಂಕ್ ಪರಿಶೀಲನೆಗೆ ಒಳಪಟ್ಟಿವೆ ಎಂಬುದು ನನಗೆ ತಿಳಿದಿದೆ.';
        case 'request_cheque_book':
          return '${value('Number of cheque leaves', 'ಕೋರಿದ ಸಂಖ್ಯೆಯ')} ಚೆಕ್ ಹಾಳೆಗಳಿರುವ ಚೆಕ್ ಪುಸ್ತಕವನ್ನು ಲಭ್ಯವಿದ್ದರೆ ನೀಡಿರಿ. ಪಡೆಯುವ ಅಥವಾ ವಿತರಣೆಯ ವಿಧಾನ ತಿಳಿಸಿ.';
        case 'update_mobile_number':
          return 'ನೋಂದಾಯಿತ ಮೊಬೈಲ್ ಸಂಖ್ಯೆಯನ್ನು ${value('Old mobile number', '[ಹಳೆಯ ಸಂಖ್ಯೆ]')} ಇಂದ ${value('New mobile number', '[ಹೊಸ ಸಂಖ್ಯೆ]')} ಗೆ ಬದಲಾಯಿಸಿ, ಗುರುತು ಪರಿಶೀಲನೆ ಪೂರ್ಣಗೊಳಿಸಬೇಕಾಗಿ ಕೋರುತ್ತೇನೆ.';
        case 'update_address':
          return 'ನನ್ನ ವಿಳಾಸವನ್ನು “${value('Current address on bank record', '[ಪ್ರಸ್ತುತ ವಿಳಾಸ]')}” ಇಂದ “${value('New address', '[ಹೊಸ ವಿಳಾಸ]')}” ಗೆ ಬದಲಾಯಿಸಿ. ಹೊಸ ವಿಳಾಸದ ಪುರಾವೆ ತೋರಿಸುತ್ತೇನೆ.';
        case 'open_fixed_deposit':
          return '${value('Amount to deposit', '[ಮೊತ್ತ]')} ಮೊತ್ತವನ್ನು ${value('Deposit period', '[ಅವಧಿ]')} ಅವಧಿಗೆ ಸ್ಥಿರ ಠೇವಣಿಯಾಗಿ ಇಡಲು ಕೋರುತ್ತೇನೆ. ಬಡ್ಡಿ ಪಾವತಿ ಆದ್ಯತೆ ${value('Interest payout preference', '[ಆದ್ಯತೆ]')}. ಲಭ್ಯ ದರ ಮತ್ತು ಷರತ್ತುಗಳನ್ನು ಮೊದಲು ತಿಳಿಸಿ.';
        case 'close_bank_account':
          return 'ನನ್ನ ಖಾತೆಯನ್ನು ಮುಚ್ಚಿ, ಉಳಿದ ಮೊತ್ತವನ್ನು ${value('How should remaining balance be handled?', '[ಸೂಚಿಸಿದ ವಿಧಾನ]')} ಪ್ರಕಾರ ನಿರ್ವಹಿಸಿ. ರದ್ದುಪಡಿಸಬೇಕಾದ ಬ್ಯಾಂಕ್ ವಸ್ತುಗಳನ್ನು ಹಿಂತಿರುಗಿಸುತ್ತೇನೆ.';
        case 'karnataka_seva_sindhu_income_caste':
          return 'ಜಾತಿ ಮತ್ತು ಆದಾಯ ಪ್ರಮಾಣಪತ್ರ ನೀಡುವಂತೆ ಅರ್ಜಿ ಸಲ್ಲಿಸುತ್ತೇನೆ. ಅರ್ಜಿಯನ್ನು ಪರಿಶೀಲಿಸಿ, ಇನ್ನಷ್ಟು ಮಾಹಿತಿ ಅಥವಾ ದಾಖಲೆ ಬೇಕಿದ್ದರೆ ತಿಳಿಸಿ.';
        default:
          return 'ನನ್ನ ${t(form.title)} ಅರ್ಜಿಯನ್ನು ಪರಿಶೀಲಿಸಿ ಮುಂದಿನ ಕ್ರಮ ತಿಳಿಸಬೇಕಾಗಿ ಕೋರುತ್ತೇನೆ.';
      }
    }

    switch (form.id) {
      case 'bank_savings_account':
        return 'Please guide me through opening a ${value('Account type requested', 'savings account')}. I will complete the bank’s identity verification and KYC steps.';
      case 'deposit_cash':
        return 'I intend to deposit the amount shown below into the selected account. Please verify the account details and provide the accepted deposit process and a receipt. This draft does not replace the bank’s official deposit slip.';
      case 'withdraw_cash':
        return 'I request to withdraw ${value('Withdrawal amount', 'the amount stated below')} using ${value('Withdrawal method', 'a method accepted by the branch')}. Please review it under the bank’s procedure; I will complete the official slip or cheque at the branch.';
      case 'neft_rtgs_transfer':
        return 'I request a transfer of ${value('Transfer amount (INR)', 'the amount shown below')} to ${value('Beneficiary full name', 'the beneficiary shown below')}. I will verify the beneficiary account and IFSC details before signing the bank’s official transfer instruction.';
      case 'apply_personal_loan':
        return 'Please consider my request for a personal loan of ${value('Loan amount requested', 'the amount stated below')} for ${value('Loan purpose', 'the purpose stated below')}. I understand eligibility and terms depend on the bank’s assessment.';
      case 'apply_credit_card':
        return 'Please review my application for ${value('Card type requested', 'a credit card')}. I understand approval, credit limit, fees, and terms depend on the bank’s assessment.';
      case 'request_cheque_book':
        return 'Please issue a cheque book with ${value('Number of cheque leaves', 'the requested number of')} leaves for my account, if available. Please advise me about collection or delivery.';
      case 'update_mobile_number':
        return 'Please replace my registered mobile number ${value('Old mobile number', '[old number]')} with ${value('New mobile number', '[new number]')} after completing identity verification.';
      case 'update_address':
        return 'Please update my recorded address from “${value('Current address on bank record', '[current address]')}” to “${value('New address', '[new address]')}”. I can present the required proof of my new address.';
      case 'open_fixed_deposit':
        return 'I request to place ${value('Amount to deposit', '[amount]')} in a fixed deposit for ${value('Deposit period', '[period]')}, with ${value('Interest payout preference', '[payout preference]')} interest payout. Please explain the available rate and terms before processing.';
      case 'close_bank_account':
        return 'Please close my account and handle the remaining balance by ${value('How should remaining balance be handled?', '[preferred method]')}. Please advise if any additional steps or charges apply.';
      case 'karnataka_seva_sindhu_income_caste':
        return 'I request the issue of a caste and income certificate. Please review my application and let me know if further information or documents are needed.';
      default:
        return 'Please review my request regarding ${form.title} and advise me about the next steps.';
    }
  }
}
