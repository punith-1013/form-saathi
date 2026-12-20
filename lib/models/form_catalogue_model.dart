import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Form field validation types supported by FormSaathi's deterministic engine.
enum FormValidationType {
  none,
  required,
  phone,
  aadhaar,
  pan,
  ifsc,
  pincode,
  dob,
  email,
  numberOnly,
  rationCard,
  customRegex,
  crossField,
}

/// A deterministic validation rule with multilingual error reporting.
class FormValidationRule {
  const FormValidationRule({
    required this.type,
    this.customRegex,
    this.errorMessageEn,
    this.errorMessageKn,
    this.customCheck,
  });

  final FormValidationType type;
  final String? customRegex;
  final String? errorMessageEn;
  final String? errorMessageKn;

  /// Optional function for cross-field consistency checks.
  final bool Function(String value, Map<String, String> allAnswers)?
  customCheck;

  ValidationResult validate(
    String value,
    Map<String, String> allAnswers,
    String language,
  ) {
    final trimmed = value.trim();

    switch (type) {
      case FormValidationType.none:
        return const ValidationResult.valid();

      case FormValidationType.required:
        if (trimmed.isEmpty) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ?? 'ಈ ವಿವರವನ್ನು ನಮೂದಿಸುವುದು ಕಡ್ಡಾಯವಾಗಿದೆ.')
                : (errorMessageEn ?? 'This field is required.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.phone:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final sanitized = trimmed.replaceAll(RegExp(r'\D'), '');
        final phoneRegex = RegExp(r'^[6-9]\d{9}$');
        if (!phoneRegex.hasMatch(sanitized)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಯವಿಟ್ಟು ಮಾನ್ಯವಾದ 10-ಅಂಕಿಯ ಮೊಬೈಲ್ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ (6-9 ರಿಂದ ಪ್ರಾರಂಭವಾಗಬೇಕು).')
                : (errorMessageEn ??
                      'Please enter a valid 10-digit mobile number starting with 6-9.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.aadhaar:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final cleanAadhaar = trimmed.replaceAll(RegExp(r'\s|-'), '');
        final aadhaarRegex = RegExp(r'^\d{12}$');
        if (!aadhaarRegex.hasMatch(cleanAadhaar)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಯವಿಟ್ಟು ಮಾನ್ಯವಾದ 12-ಅಂಕಿಯ ಆಧಾರ್ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ.')
                : (errorMessageEn ??
                      'Please enter a valid 12-digit Aadhaar number.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.pan:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
        if (!panRegex.hasMatch(trimmed.toUpperCase())) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಯವಿಟ್ಟು ಮಾನ್ಯವಾದ ಪ್ಯಾನ್ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ (ಉದಾ: ABCDE1234F).')
                : (errorMessageEn ??
                      'Please enter a valid PAN format (e.g. ABCDE1234F).'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.ifsc:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
        // If it contains the multi-line branch info, extract IFSC
        var code = trimmed.toUpperCase();
        if (code.contains('IFSC:')) {
          final parts = code.split('IFSC:');
          if (parts.length > 1) {
            code = parts[1].trim().split(RegExp(r'\s+')).first;
          }
        }
        if (!ifscRegex.hasMatch(code)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಯವಿಟ್ಟು ಮಾನ್ಯವಾದ 11-ಅಕ್ಷರದ IFSC ಕೋಡ್ ನಮೂದಿಸಿ (ಉದಾ: SBIN0000800).')
                : (errorMessageEn ??
                      'Please enter a valid 11-character IFSC code (e.g. SBIN0000800).'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.pincode:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final pinRegex = RegExp(r'^[1-9][0-9]{5}$');
        if (!pinRegex.hasMatch(trimmed)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಯವಿಟ್ಟು ಮಾನ್ಯವಾದ 6-ಅಂಕಿಯ ಪಿನ್ ಕೋಡ್ ನಮೂದಿಸಿ.')
                : (errorMessageEn ??
                      'Please enter a valid 6-digit postal PIN code.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.dob:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final dobRegex = RegExp(r'^\d{2}[/-]\d{2}[/-]\d{4}$');
        if (!dobRegex.hasMatch(trimmed)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಿನಾಂಕವನ್ನು DD/MM/YYYY ಮಾದರಿಯಲ್ಲಿ ನಮೂದಿಸಿ.')
                : (errorMessageEn ?? 'Enter date in DD/MM/YYYY format.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.email:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final emailRegex = RegExp(
          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
        );
        if (!emailRegex.hasMatch(trimmed)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಯವಿಟ್ಟು ಮಾನ್ಯವಾದ ಇಮೇಲ್ ವಿಳಾಸವನ್ನು ನಮೂದಿಸಿ.')
                : (errorMessageEn ?? 'Please enter a valid email address.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.numberOnly:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        if (int.tryParse(trimmed.replaceAll(',', '')) == null) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ?? 'ದಯವಿಟ್ಟು ಕೇವಲ ಸಂಖ್ಯೆಗಳನ್ನು ನಮೂದಿಸಿ.')
                : (errorMessageEn ?? 'Please enter numbers only.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.rationCard:
        if (trimmed.isEmpty) return const ValidationResult.valid();
        final rationRegex = RegExp(r'^[A-Za-z0-9]{6,16}$');
        if (!rationRegex.hasMatch(trimmed)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ದಯವಿಟ್ಟು ಮಾನ್ಯವಾದ ಪಡಿತರ ಚೀಟಿ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ.')
                : (errorMessageEn ??
                      'Please enter a valid Ration Card number.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.customRegex:
        if (trimmed.isEmpty || customRegex == null) {
          return const ValidationResult.valid();
        }
        if (!RegExp(customRegex!).hasMatch(trimmed)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ?? 'ನಮೂದಿಸಿದ ಮಾಹಿತಿ ಮಾನ್ಯವಾಗಿಲ್ಲ.')
                : (errorMessageEn ??
                      'The entered value is not in valid format.'),
          );
        }
        return const ValidationResult.valid();

      case FormValidationType.crossField:
        if (customCheck != null && !customCheck!(trimmed, allAnswers)) {
          return ValidationResult.invalid(
            language == 'kn'
                ? (errorMessageKn ??
                      'ಹಿಂದಿನ ಉತ್ತರಗಳೊಂದಿಗೆ ಹೊಂದಾಣಿಕೆಯಾಗುತ್ತಿಲ್ಲ.')
                : (errorMessageEn ?? 'Inconsistent with previous responses.'),
          );
        }
        return const ValidationResult.valid();
    }
  }
}

/// Validation result with pass/fail status and optional message.
class ValidationResult {
  const ValidationResult({required this.isValid, this.errorMessage});

  const ValidationResult.valid() : isValid = true, errorMessage = null;

  const ValidationResult.invalid(String message)
    : isValid = false,
      errorMessage = message;

  final bool isValid;
  final String? errorMessage;
}

/// Sensitive secret detection guardrail to protect users against accidental disclosure.
class SensitiveSecretGuard {
  static const List<String> sensitiveTerms = [
    'atm pin',
    'mpin',
    'netbanking password',
    'password',
    'cvv',
    'cvv2',
    'otp',
    'one time password',
    'card pin',
    'login pin',
  ];

  /// Checks if the input looks like an ATM PIN, CVV, OTP, or password.
  static String? detectSecretLeak(String input) {
    final lower = input.toLowerCase().trim();
    if (lower.isEmpty) return null;

    // Direct sensitive keyword presence
    for (final term in sensitiveTerms) {
      if (lower.contains(term)) {
        return 'Detected potential secret reference ("$term"). FormSaathi NEVER asks for ATM PINs, CVVs, passwords, or OTPs.';
      }
    }

    // 3-digit CVV detection if input is exactly 3 digits and labeled like card code
    if (RegExp(r'^\d{3}$').hasMatch(lower) &&
        (lower.contains('cvv') || lower.contains('cvc'))) {
      return 'Looks like a 3-digit card CVV code. Never share your card security code!';
    }

    // Standalone password patterns or 4-digit PIN keywords
    if (RegExp(
      r'(?:pin|cvv|otp|password)\s*[:=]\s*\d+',
      caseSensitive: false,
    ).hasMatch(input)) {
      return 'Sensitive credential detected. Never enter your password, PIN, or OTP into FormSaathi.';
    }

    return null;
  }
}

/// Definition of a single question/field in a form.
class FormFieldItem {
  const FormFieldItem({
    required this.label,
    required this.help,
    required this.hint,
    this.example = '',
    this.keyboardType = TextInputType.text,
    this.options = const [],
    this.validationRules = const [
      FormValidationRule(type: FormValidationType.required),
    ],
    this.isSensitive = false,
    this.dependsOnField,
  });

  final String label;
  final String help;
  final String hint;
  final String example;
  final TextInputType keyboardType;
  final List<String> options;
  final List<FormValidationRule> validationRules;
  final bool isSensitive;
  final String? dependsOnField;

  /// Runs all validation rules deterministically.
  ValidationResult validate(
    String value,
    Map<String, String> allAnswers,
    String language,
  ) {
    // 1. First run sensitive guardrail
    final secretLeak = SensitiveSecretGuard.detectSecretLeak(value);
    if (secretLeak != null) {
      return ValidationResult.invalid(
        language == 'kn'
            ? 'ಸುರಕ್ಷತಾ ಎಚ್ಚರಿಕೆ: FormSaathi ಎಂದಿಗೂ ರಹಸ್ಯ ಪಾಸ್‌ವರ್ಡ್, ATM ಪಿನ್, CVV ಅಥವಾ OTP ಕೇಳುವುದಿಲ್ಲ. ದಯವಿಟ್ಟು ಇದನ್ನು ತೆಗೆದುಹಾಕಿ.'
            : secretLeak,
      );
    }

    // 2. Run deterministic validation rules
    for (final rule in validationRules) {
      final res = rule.validate(value, allAnswers, language);
      if (!res.isValid) {
        return res;
      }
    }
    return const ValidationResult.valid();
  }
}

/// Required document checklist item.
class FormDocumentItem {
  const FormDocumentItem({
    required this.name,
    required this.original,
    required this.copy,
    required this.note,
  });

  final String name;
  final String original;
  final String copy;
  final String note;
}

/// Complete specification of a public service or banking form.
class FormCatalogueItem {
  const FormCatalogueItem({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.icon,
    required this.fields,
    required this.documents,
    required this.officialSourceUrl,
    required this.lastCheckedDate,
    this.letterPurpose,
    this.isPublicService = false,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final IconData icon;
  final List<FormFieldItem> fields;
  final List<FormDocumentItem> documents;
  final String officialSourceUrl;
  final String lastCheckedDate;
  final String? letterPurpose;
  final bool isPublicService;

  FormCatalogueItem copyWith({
    List<FormFieldItem>? fields,
    String? officialSourceUrl,
    String? lastCheckedDate,
  }) =>
      FormCatalogueItem(
        id: id,
        title: title,
        category: category,
        summary: summary,
        icon: icon,
        fields: fields ?? this.fields,
        documents: documents,
        officialSourceUrl: officialSourceUrl ?? this.officialSourceUrl,
        lastCheckedDate: lastCheckedDate ?? this.lastCheckedDate,
        letterPurpose: letterPurpose,
        isPublicService: isPublicService,
      );
}

/// Locally saved draft with explicit consent status.
class SavedDraft {
  const SavedDraft({
    required this.formTitle,
    required this.answers,
    this.nextQuestionIndex = 0,
    required this.lastUpdated,
    this.hasSaveConsent = true,
  });

  final String formTitle;
  final Map<String, String> answers;
  final int nextQuestionIndex;
  final DateTime lastUpdated;
  final bool hasSaveConsent;

  Map<String, dynamic> toJson() => {
    'formTitle': formTitle,
    'serviceTitle':
        formTitle, // For backward compatibility with existing storage
    'answers': answers,
    'nextQuestionIndex': nextQuestionIndex,
    'lastUpdated': lastUpdated.toIso8601String(),
    'hasSaveConsent': hasSaveConsent,
  };

  factory SavedDraft.fromJson(Map<String, dynamic> json) {
    return SavedDraft(
      formTitle:
          json['formTitle']?.toString() ??
          json['serviceTitle']?.toString() ??
          '',
      answers:
          (json['answers'] as Map<dynamic, dynamic>?)?.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          ) ??
          {},
      nextQuestionIndex: (json['nextQuestionIndex'] as num?)?.toInt() ?? 0,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'].toString()) ?? DateTime.now()
          : DateTime.now(),
      hasSaveConsent:
          json['hasSaveConsent'] == true || json['hasSaveConsent'] == null,
    );
  }
}

/// Public aliases for domain compatibility.
typedef BankField = FormFieldItem;
typedef BankDocument = FormDocumentItem;
typedef BankService = FormCatalogueItem;
typedef SavedBankDraft = SavedDraft;

/// Helper functions for input formatting.
bool isNameField(FormFieldItem field) =>
    field.label.toLowerCase().contains('name') ||
    field.label.toLowerCase().contains('nominee');

bool isDigitsOnlyField(FormFieldItem field) {
  final label = field.label.toLowerCase();
  return field.keyboardType == TextInputType.number ||
      field.keyboardType == TextInputType.phone ||
      label.contains('account number') ||
      label.contains('amount') ||
      label.contains('income') ||
      label.contains('pincode') ||
      label.contains('pin code') ||
      label.contains('aadhaar') ||
      label.contains('cheque leaves');
}

List<TextInputFormatter> formattersForField(FormFieldItem field) {
  if (isNameField(field)) {
    return [
      FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z\u0C80-\u0CFF .'-]")),
      FilteringTextInputFormatter.deny(RegExp(r'[0-9\u0CE6-\u0CEF]')),
    ];
  }
  if (isDigitsOnlyField(field)) {
    return [FilteringTextInputFormatter.digitsOnly];
  }
  if (field.keyboardType == TextInputType.datetime) {
    return [FilteringTextInputFormatter.allow(RegExp(r'[0-9/.-]'))];
  }
  if (field.label.toLowerCase().contains('email')) {
    return [FilteringTextInputFormatter.deny(RegExp(r'\s'))];
  }
  return const [];
}

String filterFieldInput(FormFieldItem field, String value) {
  if (isNameField(field)) {
    return value
        .replaceAll(RegExp(r"[^A-Za-z\u0C80-\u0CFF .'-]"), '')
        .replaceAll(RegExp(r'[\u0CE6-\u0CEF]'), '');
  }
  if (isDigitsOnlyField(field)) return value.replaceAll(RegExp(r'\D'), '');
  if (field.keyboardType == TextInputType.datetime) {
    return value.replaceAll(RegExp(r'[^0-9/.-]'), '');
  }
  if (field.label.toLowerCase().contains('email')) {
    return value.replaceAll(RegExp(r'\s'), '');
  }
  return value;
}
