import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/bank_form_template.dart';
import '../models/form_catalogue_model.dart';
import '../models/guided_form_template.dart';

/// Bridges any [BankFormTemplate] from `assets/bank_forms/` into the interactive
/// [GuidedFormScanScreen] experience (step-by-step highlight, live value overlay,
/// multi-page navigation, EN/KN guidance, and exact PDF export).
class BankGuidedAdapter {
  BankGuidedAdapter._();

  static final _sectionCache = Expando<List<List<BankFormSlot>>>();

  /// Sections of the SBI individual account form, in reading order.
  static const sbiSections = <List<String>>[
    ['branch', 'field/Branch code', 'field/Application date'],
    ['name'],
    ['dob', 'gender', 'marital'],
    ['parent', 'relation'],
    ['income', 'pan'],
    ['mobile', 'email'],
    ['address', 'city', 'district', 'state', 'pin', 'country'],
  ];

  static String fieldLabel(String key) => switch (key) {
    'name' => 'Full name',
    'branch' => 'Branch name',
    'dob' => 'Date of birth',
    'gender' => 'Gender',
    'marital' => 'Marital status',
    'parent' => 'Parent or spouse name',
    'relation' => 'Relationship for parent or spouse',
    'income' => 'Annual income (INR)',
    'pan' => 'PAN card number',
    'mobile' => 'Mobile number',
    'email' => 'Email address',
    'address' => 'Current address',
    'city' => 'Residential city',
    'district' => 'Residential district',
    'state' => 'Residential state',
    'pin' => 'PIN code',
    'country' => 'Country of residence',
    _ => _labelForKeyEn(key),
  };

  static String fieldLabelKn(String key) =>
      const {
        'branch': 'ಶಾಖೆಯ ಹೆಸರು',
        'field/Branch code': 'ಶಾಖೆ ಕೋಡ್',
        'field/Application date': 'ಅರ್ಜಿ ದಿನಾಂಕ',
        'name': 'ಪೂರ್ಣ ಹೆಸರು',
        'dob': 'ಜನ್ಮ ದಿನಾಂಕ',
        'gender': 'ಲಿಂಗ',
        'marital': 'ವೈವಾಹಿಕ ಸ್ಥಿತಿ',
        'parent': 'ತಂದೆ, ತಾಯಿ ಅಥವಾ ಪತಿ/ಪತ್ನಿಯ ಹೆಸರು',
        'relation': 'ಸಂಬಂಧ',
        'income': 'ವಾರ್ಷಿಕ ಆದಾಯ (ರೂ.)',
        'pan': 'ಪ್ಯಾನ್ ಸಂಖ್ಯೆ',
        'mobile': 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
        'email': 'ಇಮೇಲ್ ವಿಳಾಸ',
        'address': 'ಪ್ರಸ್ತುತ ವಿಳಾಸ',
        'city': 'ನಗರ',
        'district': 'ಜಿಲ್ಲೆ',
        'state': 'ರಾಜ್ಯ',
        'pin': 'ಪಿನ್ ಕೋಡ್',
        'country': 'ದೇಶ',
        'check/Account type': 'ಖಾತೆ ಪ್ರಕಾರ',
        'check/Address type': 'ವಿಳಾಸ ಪ್ರಕಾರ',
        'check/Transfer type': 'ವರ್ಗಾವಣೆ ಪ್ರಕಾರ',
        'check/Beneficiary account type': 'ಫಲಾನುಭವಿ ಖಾತೆ ಪ್ರಕಾರ',
        'check/Balance settlement mode': 'ಶಿಲ್ಕು ಪಾವತಿ ವಿಧಾನ',
        'check/Reason for closure': 'ಮುಚ್ಚುವ ಕಾರಣ',
        'check/Debit frequency': 'ಡೆಬಿಟ್ ಆವರ್ತನ',
        'check/Debit type': 'ಡೆಬಿಟ್ ಪ್ರಕಾರ',
        'check/Frequency': 'ಆವರ್ತನ',
        'check/Proceeds destination': 'ಮೊತ್ತ ಜಮಾ ಸ್ಥಳ',
        'check/Maturity instruction': 'ಪಕ್ವತಾ ಸೂಚನೆ',
        'check/Mode of operation': 'ಕಾರ್ಯನಿರ್ವಹಣಾ ವಿಧಾನ',
        'check/Nomination action': 'ನಾಮನಿರ್ದೇಶನ ಕ್ರಮ',
        'check/Card request': 'ಕಾರ್ಡ್ ವಿನಂತಿ',
        'check/Gender': 'ಲಿಂಗ',
        'check/Loan type': 'ಸಾಲದ ಪ್ರಕಾರ',
        'check/Interest rate type': 'ಬಡ್ಡಿ ದರ ಆಯ್ಕೆ',
        'field/Withdrawal amount (INR)': 'ಹಿಂಪಡೆಯುವ ಮೊತ್ತ (ರೂ.)',
        'field/Loan purpose': 'ಸಾಲದ ಉದ್ದೇಶ',
        'field/Tenure months': 'ಅವಧಿ (ತಿಂಗಳುಗಳು)',
        'field/Application place': 'ಸ್ಥಳ',
      }[key] ??
      fieldLabel(key);

  /// Normalizes option-specific slot keys into a single logical field key so
  /// mutually exclusive checkboxes/radio buttons appear once per group.
  static String canonicalKey(String key) {
    if (key.startsWith('check/')) return key.split('=').first;
    if (key.contains(':')) return key.split(':').first;
    return key;
  }

  static List<String> fieldOptions(String key) => switch (key) {
    'gender' => ['Male', 'Female', 'Transgender'],
    'marital' => ['Married', 'Unmarried', 'Single', 'Divorced'],
    'relation' => ['Father', 'Mother', 'Spouse'],
    _ => const [],
  };

  /// Returns all mutually exclusive selectable options for [key] on [bank],
  /// covering `check/Group=Option`, `gender:Option`, `marital:Option`, and
  /// `relation:Option`.
  static List<String> fieldOptionsFor(BankFormTemplate bank, String key) {
    final canonical = canonicalKey(key);
    final found = <String>{};
    if (canonical.startsWith('check/')) {
      final prefix = '$canonical=';
      for (final slot in bank.slots) {
        if (slot.key.startsWith(prefix)) {
          found.add(slot.key.substring(prefix.length));
        }
      }
      return found.toList();
    }
    if (canonical == 'gender' ||
        canonical == 'marital' ||
        canonical == 'relation') {
      final prefix = '$canonical:';
      for (final slot in bank.slots) {
        if (slot.key.startsWith(prefix)) {
          found.add(slot.key.substring(prefix.length));
        }
      }
      if (found.isNotEmpty) return found.toList();
    }
    return fieldOptions(canonical);
  }

  static ({FormTemplate template, Map<String, int> stepPages}) _sbiGuided(
    BankFormTemplate bank,
  ) {
    const titles = [
      'BRANCH NAME & CODE',
      'APPLICANT FULL NAME',
      'DATE OF BIRTH & PERSONAL DETAILS',
      'FAMILY DETAILS',
      'INCOME & PAN',
      'MOBILE & EMAIL',
      'RESIDENTIAL ADDRESS',
    ];
    const kn = [
      'ಶಾಖೆಯ ಹೆಸರು ಮತ್ತು ಕೋಡ್',
      'ಅರ್ಜಿದಾರರ ಪೂರ್ಣ ಹೆಸರು',
      'ಜನ್ಮ ದಿನಾಂಕ ಮತ್ತು ವೈಯಕ್ತಿಕ ವಿವರಗಳು',
      'ಕುಟುಂಬದ ವಿವರಗಳು',
      'ಆದಾಯ ಮತ್ತು ಪ್ಯಾನ್',
      'ಮೊಬೈಲ್ ಮತ್ತು ಇಮೇಲ್',
      'ವಾಸದ ವಿಳಾಸ',
    ];
    const instructions = [
      'Enter the SBI branch name, branch code and application date.',
      'Enter your full name as shown on your identity document.',
      'Enter your date of birth and select the applicable details.',
      'Enter the requested family name and select the relationship.',
      'Enter your annual income and PAN if applicable.',
      'Enter your mobile number and email address.',
      'Enter your residential address and location details.',
    ];
    const instructionsKn = [
      'SBI ಶಾಖೆಯ ಹೆಸರು, ಶಾಖೆ ಕೋಡ್ ಮತ್ತು ಅರ್ಜಿ ದಿನಾಂಕ ನಮೂದಿಸಿ.',
      'ಗುರುತಿನ ದಾಖಲೆಯಲ್ಲಿರುವಂತೆ ನಿಮ್ಮ ಪೂರ್ಣ ಹೆಸರು ನಮೂದಿಸಿ.',
      'ಜನ್ಮ ದಿನಾಂಕ ನಮೂದಿಸಿ ಮತ್ತು ಸೂಕ್ತ ವಿವರಗಳನ್ನು ಆಯ್ಕೆಮಾಡಿ.',
      'ಕುಟುಂಬದ ಹೆಸರು ಮತ್ತು ಸಂಬಂಧವನ್ನು ನಮೂದಿಸಿ.',
      'ವಾರ್ಷಿಕ ಆದಾಯ ಮತ್ತು ಅನ್ವಯಿಸಿದರೆ ಪ್ಯಾನ್ ನಮೂದಿಸಿ.',
      'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ ಮತ್ತು ಇಮೇಲ್ ವಿಳಾಸ ನಮೂದಿಸಿ.',
      'ವಾಸದ ವಿಳಾಸ ಮತ್ತು ಸ್ಥಳದ ವಿವರಗಳನ್ನು ನಮೂದಿಸಿ.',
    ];
    const bounds = <Rect>[
      Rect.fromLTRB(35, 145, 950, 218),
      Rect.fromLTRB(115, 370, 950, 426),
      Rect.fromLTRB(115, 460, 590, 515),
      Rect.fromLTRB(115, 518, 930, 569),
      Rect.fromLTRB(80, 920, 950, 1054),
      Rect.fromLTRB(88, 1274, 950, 1301),
      Rect.fromLTRB(95, 318, 950, 440),
    ];
    final pages = <String, int>{};
    final steps = <FormSectionStep>[];
    for (var i = 0; i < sbiSections.length; i++) {
      final id = 'sbi-section-$i';
      final r = bounds[i];
      pages[id] = i == 6 ? 1 : 0;
      steps.add(
        FormSectionStep(
          id: id,
          order: i + 1,
          titleEn: titles[i],
          titleKn: kn[i],
          instructionEn: instructions[i],
          instructionKn: instructionsKn[i],
          hintEn: i == 0
              ? 'Ask the branch for its code if you do not know it.'
              : 'Check your details against your documents.',
          hintKn: i == 0
              ? 'ಕೋಡ್ ತಿಳಿಯದಿದ್ದರೆ ಶಾಖೆಯಲ್ಲಿ ಕೇಳಿ.'
              : 'ನಿಮ್ಮ ದಾಖಲೆಗಳೊಂದಿಗೆ ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.',
          exampleEn: i == 0 ? 'Jayanagar Branch · DD/MM/YYYY' : '',
          exampleKn: i == 0 ? 'ಜಯನಗರ ಶಾಖೆ · DD/MM/YYYY' : '',
          placeholderEn: 'Fill this section',
          placeholderKn: 'ಈ ವಿಭಾಗ ಭರ್ತಿ ಮಾಡಿ',
          normalizedRect: Rect.fromLTRB(
            r.left / bank.imageWidth,
            r.top / bank.imageHeight,
            r.right / bank.imageWidth,
            r.bottom / bank.imageHeight,
          ),
        ),
      );
    }
    return (
      template: FormTemplate(
        id: 'sbi-guided-account',
        nameEn: 'SBI Account Form',
        nameKn: 'SBI ಖಾತೆ ಫಾರ್ಮ್',
        shortNameEn: 'SBI Account Form',
        shortNameKn: 'SBI ಖಾತೆ ಫಾರ್ಮ್',
        keywords: const [],
        catalogueFormTitle: serviceTitle(bank.formId),
        steps: steps,
      ),
      stepPages: pages,
    );
  }

  static const Map<String, String> _slotLabelsEn = {
    'name': 'Applicant Full Name',
    'holder': 'Account Holder Name',
    'acct': 'Account Number',
    'branch': 'Branch Name',
    'mobile': 'Mobile Number',
    'email': 'Email Address',
    'pan': 'PAN Number',
    'dob': 'Date of Birth',
    'address': 'Residential Address',
    'city': 'City / Town',
    'state': 'State',
    'pin': 'PIN Code',
    'amountWords': 'Amount in Words',
  };

  static const Map<String, String> _slotLabelsKn = {
    'name': 'ಅರ್ಜಿದಾರರ ಪೂರ್ಣ ಹೆಸರು',
    'holder': 'ಖಾತೆದಾರರ ಹೆಸರು',
    'acct': 'ಖಾತೆ ಸಂಖ್ಯೆ',
    'branch': 'ಶಾಖೆಯ ಹೆಸರು',
    'mobile': 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
    'email': 'ಇಮೇಲ್ ವಿಳಾಸ',
    'pan': 'ಪ್ಯಾನ್ (PAN) ಸಂಖ್ಯೆ',
    'dob': 'ಜನ್ಮ ದಿನಾಂಕ',
    'address': 'ವಾಸಸ್ಥಳದ ವಿಳಾಸ',
    'city': 'ನಗರ / ಪಟ್ಟಣ',
    'state': 'ರಾಜ್ಯ',
    'pin': 'ಪಿನ್ ಕೋಡ್',
    'amountWords': 'ಪದಗಳಲ್ಲಿ ಮೊತ್ತ',
  };

  static String serviceTitle(String formId) {
    for (final item in formCatalogueList) {
      if (item.id == formId) return item.title;
    }
    return formId
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  /// Group nearby entry boxes AND selectable checkbox/radio groups on each
  /// source page into logical guided sections. Static auto-marks (`regular`,
  /// `mark`) are omitted so users are only asked for real inputs.
  static List<List<BankFormSlot>> sectionGroups(BankFormTemplate bank) {
    return _sectionCache[bank] ??= _buildSectionGroups(bank);
  }

  static List<List<BankFormSlot>> _buildSectionGroups(BankFormTemplate bank) {
    final slots =
        bank.slots.where((s) => s.key != 'regular' && s.key != 'mark').toList()
          ..sort((a, b) {
            final page = a.page.compareTo(b.page);
            return page != 0 ? page : a.y.compareTo(b.y);
          });
    final groups = <List<BankFormSlot>>[];
    final seen = <String>{};
    for (final slot in slots) {
      final canonical = canonicalKey(slot.key);
      if (!seen.add(canonical)) continue;
      if (groups.isEmpty ||
          groups.last.first.page != slot.page ||
          slot.y - groups.last.first.y > bank.imageHeight * 0.15 ||
          groups.last.length >= 6) {
        groups.add([]);
      }
      groups.last.add(slot);
    }
    return List.unmodifiable(
      groups.map((group) => List<BankFormSlot>.unmodifiable(group)),
    );
  }

  /// Computes the bounding rect for a section group, expanding to include all
  /// option checkboxes/radios belonging to any selectable field in the group.
  static Rect sectionBounds(BankFormTemplate bank, List<BankFormSlot> group) {
    final canonicals = group.map((s) => canonicalKey(s.key)).toSet();
    final page = group.first.page;
    var bounds = Rect.zero;
    for (final slot in bank.slots) {
      if (slot.page != page) continue;
      if (!canonicals.contains(canonicalKey(slot.key))) continue;
      final rect = slot.normalized(bank);
      bounds = bounds.isEmpty ? rect : bounds.expandToInclude(rect);
    }
    return bounds;
  }

  static ({FormTemplate template, Map<String, int> stepPages})? _groupedGuided(
    BankFormTemplate bank,
  ) {
    final groups = sectionGroups(bank);
    if (groups.isEmpty) return null;
    final pages = <String, int>{};
    final steps = <FormSectionStep>[];
    for (var i = 0; i < groups.length; i++) {
      final group = groups[i];
      final id = 'bank-section-$i';
      pages[id] = group.first.page;
      final bounds = sectionBounds(bank, group);
      final firstKey = canonicalKey(group.first.key);
      steps.add(
        FormSectionStep(
          id: id,
          order: i + 1,
          titleEn: 'Section ${i + 1} · ${fieldLabel(firstKey)}',
          titleKn: 'ವಿಭಾಗ ${i + 1} · ${fieldLabelKn(firstKey)}',
          instructionEn:
              'Fill the highlighted fields on the ${bank.bank} form.',
          instructionKn:
              '${bank.bank} ಫಾರ್ಮ್‌ನ ಹೈಲೈಟ್ ಮಾಡಿದ ವಿವರಗಳನ್ನು ನಮೂದಿಸಿ.',
          hintEn: 'Check the details against your documents.',
          hintKn: 'ನಿಮ್ಮ ದಾಖಲೆಗಳೊಂದಿಗೆ ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.',
          exampleEn: '',
          exampleKn: '',
          placeholderEn: 'Fill this section',
          placeholderKn: 'ಈ ವಿಭಾಗ ಭರ್ತಿ ಮಾಡಿ',
          normalizedRect: bounds,
          isRequired: false,
        ),
      );
    }
    final name = '${bank.bank} · ${serviceTitle(bank.formId)}';
    return (
      template: FormTemplate(
        id: 'grouped-${bank.folder}',
        nameEn: name,
        nameKn: name,
        shortNameEn: name,
        shortNameKn: name,
        keywords: const [],
        steps: steps,
      ),
      stepPages: pages,
    );
  }

  static FormCatalogueItem resolveCatalogueItem(BankFormTemplate t) {
    for (final item in formCatalogueList) {
      if (item.id == t.formId) return item;
    }
    return FormCatalogueItem(
      id: t.formId,
      title: '${t.bank} — ${serviceTitle(t.formId)}',
      category: 'Banking Services',
      summary: 'Official ${t.bank} source form',
      icon: Icons.account_balance_rounded,
      fields: const [],
      documents: const [],
      officialSourceUrl: t.sourceUrl,
      lastCheckedDate: '2026-12-24',
      letterPurpose: '${t.bank} ${serviceTitle(t.formId)} request',
    );
  }

  /// Converts a [BankFormTemplate] into a [FormTemplate] and a map of
  /// `step.id -> 0-indexed page number`.
  static ({FormTemplate template, Map<String, int> stepPages}) toGuidedTemplate(
    BankFormTemplate bankTemplate,
  ) {
    if (bankTemplate.folder == 'sbi') return _sbiGuided(bankTemplate);
    final grouped = _groupedGuided(bankTemplate);
    if (grouped != null) return grouped;
    final seenKeys = <String>{};
    final steps = <FormSectionStep>[];
    final stepPages = <String, int>{};

    var order = 1;
    for (final slot in bankTemplate.slots) {
      // Skip checkbox options that share the same field question, or duplicate
      // counterfoil slots so the user is asked each field once.
      final normalizedKey = slot.key.startsWith('check/')
          ? slot.key.split('=').first
          : slot.key;
      if (!seenKeys.add(normalizedKey)) continue;

      final labelEn = _labelForKeyEn(normalizedKey);
      final labelKn = _labelForKeyKn(normalizedKey);
      final isCheck = normalizedKey.startsWith('check/');
      final checkOptions = isCheck
          ? bankTemplate.slots
                .where((s) => s.key.startsWith('$normalizedKey='))
                .map((s) => s.key.split('=').last)
                .toSet()
                .join(' / ')
          : '';

      final rect = Rect.fromLTWH(
        (slot.x / bankTemplate.imageWidth).clamp(0.0, 0.98),
        (slot.y / bankTemplate.imageHeight).clamp(0.0, 0.98),
        (slot.width / bankTemplate.imageWidth).clamp(0.02, 1.0),
        (slot.height / bankTemplate.imageHeight).clamp(0.015, 1.0),
      );

      final stepId = normalizedKey;
      stepPages[stepId] = slot.page.clamp(0, bankTemplate.pages - 1);

      steps.add(
        FormSectionStep(
          id: stepId,
          order: order++,
          titleEn: labelEn,
          titleKn: labelKn,
          instructionEn: isCheck
              ? 'Choose one option ($checkOptions) to mark on the ${bankTemplate.bank} form.'
              : 'Enter $labelEn for the highlighted box on the ${bankTemplate.bank} form.',
          instructionKn: isCheck
              ? '${bankTemplate.bank} ಫಾರ್ಮ್‌ನಲ್ಲಿ ಗುರುತಿಸಲು ಒಂದು ಆಯ್ಕೆಯನ್ನು ($checkOptions) ನಮೂದಿಸಿ.'
              : 'ಹೈಲೈಟ್ ಮಾಡಿದ ${bankTemplate.bank} ಫಾರ್ಮ್ ಬಾಕ್ಸ್‌ಗಾಗಿ $labelKn ನಮೂದಿಸಿ.',
          hintEn: isCheck
              ? 'Options: $checkOptions'
              : 'Matches official box on page ${slot.page + 1}',
          hintKn: isCheck
              ? 'ಆಯ್ಕೆಗಳು: $checkOptions'
              : 'ಪುಟ ${slot.page + 1} ರಲ್ಲಿನ ಅಧಿಕೃತ ಬಾಕ್ಸ್',
          exampleEn: _exampleForKey(normalizedKey, checkOptions),
          exampleKn: _exampleForKey(normalizedKey, checkOptions),
          placeholderEn: isCheck ? checkOptions : 'Enter $labelEn',
          placeholderKn: isCheck ? checkOptions : '$labelKn ನಮೂದಿಸಿ',
          normalizedRect: rect,
          keyboardType: _keyboardForKey(normalizedKey),
          isRequired: false,
          catalogueFieldLabel: normalizedKey,
        ),
      );
    }

    final catItem = resolveCatalogueItem(bankTemplate);
    final guided = FormTemplate(
      id: '${bankTemplate.bank}_${bankTemplate.formId}_${bankTemplate.folder}',
      nameEn: '${bankTemplate.bank} — ${serviceTitle(bankTemplate.formId)}',
      nameKn: '${bankTemplate.bank} — ${serviceTitle(bankTemplate.formId)}',
      shortNameEn:
          '${bankTemplate.bank} (${serviceTitle(bankTemplate.formId)})',
      shortNameKn:
          '${bankTemplate.bank} (${serviceTitle(bankTemplate.formId)})',
      catalogueFormTitle: catItem.title,
      keywords: const [],
      steps: steps,
    );

    return (template: guided, stepPages: stepPages);
  }

  /// Builds an answers map compatible with [BankFormTemplate.valueFor] and
  /// [PdfExportService.buildDraftPdf] from the guided step answers.
  static Map<String, String> buildAnswersForExport(
    BankFormTemplate bankTemplate,
    Map<String, String> stepAnswers,
  ) {
    final out = <String, String>{
      'Select Bank': bankTemplate.bank,
      'Bank and branch': 'Bank: ${bankTemplate.bank}',
    };
    for (final entry in stepAnswers.entries) {
      final v = entry.value.trim();
      if (v.isEmpty) continue;
      final k = entry.key;
      if (k.startsWith('field/')) {
        out[k.substring(6)] = v;
      } else if (k.startsWith('check/')) {
        out[k.substring(6)] = v;
      } else if (k == 'name') {
        out['Applicant full name'] = v;
        out['Full name'] = v;
      } else if (k == 'holder') {
        out['Account holder name'] = v;
        out['Applicant full name'] = v;
      } else if (k == 'acct') {
        out['Account number'] = v;
      } else if (k == 'branch') {
        out['Branch name'] = v;
      } else if (k == 'mobile') {
        out['Mobile number'] = v;
      } else if (k == 'email') {
        out['Email address'] = v;
      } else if (k == 'pan') {
        out['PAN card number'] = v;
      } else if (k == 'dob') {
        out['Date of birth'] = v;
      } else if (k == 'address') {
        out['Residential address'] = v;
      } else if (k == 'city') {
        out['City / District'] = v;
      } else if (k == 'state') {
        out['State'] = v;
      } else if (k == 'pin') {
        out['PIN code'] = v;
      } else if (k == 'amountWords') {
        out['Amount in words'] = v;
      } else if (k == 'parent') {
        out['Parent or spouse name'] = v;
      } else if (k == 'relation') {
        out['Relationship for parent or spouse'] = v;
      } else if (k == 'gender') {
        out['Gender'] = v;
      } else if (k == 'marital') {
        out['Marital status'] = v;
      } else if (k == 'income') {
        out['Annual income (INR)'] = v;
      } else if (k == 'address') {
        out['Current address'] = v;
      } else if (k == 'city') {
        out['Residential city'] = v;
      } else if (k == 'district') {
        out['Residential district'] = v;
      } else if (k == 'state') {
        out['Residential state'] = v;
      } else if (k == 'pin') {
        out['PIN code'] = v;
      } else if (k == 'country') {
        out['Country of residence'] = v;
      }
      out[k] = v;
    }
    final existingBankBranch = (stepAnswers['Bank and branch'] ?? '').trim();
    if (existingBankBranch.isNotEmpty) {
      out['Bank and branch'] = existingBankBranch;
    } else if ((out['Branch name'] ?? '').isNotEmpty) {
      out['Bank and branch'] =
          'Bank: ${bankTemplate.bank}\nBranch: ${out['Branch name']}';
    }
    return out;
  }

  static String _labelForKeyEn(String key) {
    if (_slotLabelsEn.containsKey(key)) return _slotLabelsEn[key]!;
    if (key.startsWith('field/')) return key.substring(6);
    if (key.startsWith('check/')) return key.substring(6);
    return key;
  }

  static String _labelForKeyKn(String key) {
    if (_slotLabelsKn.containsKey(key)) return _slotLabelsKn[key]!;
    if (key.startsWith('field/')) return key.substring(6);
    if (key.startsWith('check/')) return key.substring(6);
    return key;
  }

  static String _exampleForKey(String key, String checkOptions) {
    if (key.startsWith('check/')) {
      return checkOptions.split(' / ').first;
    }
    switch (key) {
      case 'name':
      case 'holder':
      case 'field/Applicant full name':
        return 'Ramesh Kumar';
      case 'acct':
        return '123456789012';
      case 'mobile':
        return '9876543210';
      case 'pan':
        return 'ABCDE1234F';
      case 'dob':
        return '15/08/1992';
      case 'pin':
        return '560001';
      case 'email':
        return 'ramesh@example.com';
      case 'field/Beneficiary IFSC code':
        return 'BARB0BENGAL';
      default:
        return '';
    }
  }

  static TextInputType _keyboardForKey(String key) {
    if (key == 'acct' || key == 'mobile' || key == 'pin') {
      return TextInputType.number;
    }
    if (key == 'email') return TextInputType.emailAddress;
    if (key.toLowerCase().contains('amount')) return TextInputType.number;
    return TextInputType.text;
  }
}
