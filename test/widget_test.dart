import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:form_saathi/main.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    appLanguageNotifier.value = 'en';
    await AccessibilityService.instance.init();
  });

  testWidgets('Smoke test: App launches with WelcomeAccessibilityScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FormSaathiApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to FormSaathi'), findsOneWidget);
    expect(find.text('Accessibility Settings'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Language switching test (EN to KN and back)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FormSaathiApp());
    await tester.pumpAndSettle();

    // Verify initial English
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Kannada button
    final kannadaBtn = find.text('ಕನ್ನಡ');
    expect(kannadaBtn, findsOneWidget);
    await tester.tap(kannadaBtn);
    await tester.pumpAndSettle();

    // Verify Kannada translation rendered
    expect(find.text('ಪ್ರಾರಂಭಿಸಿ'), findsOneWidget);
    expect(appLanguageNotifier.value, 'kn');

    // Switch back to English
    final englishBtn = find.text('English');
    expect(englishBtn, findsOneWidget);
    await tester.tap(englishBtn);
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
    expect(appLanguageNotifier.value, 'en');
  });

  testWidgets('Form selection and Overview screen rendering',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FormSaathiApp());
    await tester.pumpAndSettle();

    // Navigate to Home
    final getStarted = find.text('Get Started');
    await tester.ensureVisible(getStarted);
    await tester.tap(getStarted);
    await tester.pumpAndSettle();

    expect(find.text('FormSaathi'), findsOneWidget);
    expect(
      find.textContaining('FormSaathi is not an official bank or government app'),
      findsOneWidget,
    );

    // Step 1: Banking category -> Open a savings account
    await tester.tap(find.text('Banking'));
    await tester.pumpAndSettle();
    expect(find.text('Open a savings account'), findsOneWidget);

    // Switch back to Step 1 and choose Government services
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Government services'));
    await tester.pumpAndSettle();
    expect(find.text('Seva Sindhu - Caste & Income Certificate'), findsOneWidget);

    // Tap on Karnataka Seva Sindhu Form
    final sevaSindhu = find.text('Seva Sindhu - Caste & Income Certificate');
    await tester.ensureVisible(sevaSindhu);
    await tester.tap(sevaSindhu);
    await tester.pumpAndSettle();

    // Verify Overview screen elements
    expect(
      find.text('Draft Only — Not an Official Submission or Eligibility Guarantee'),
      findsOneWidget,
    );
    expect(find.textContaining('https://sevasindhu.karnataka.gov.in'), findsOneWidget);
    expect(find.text('Bring these documents'), findsOneWidget);
    expect(find.text('Start answering questions'), findsOneWidget);
  });

  testWidgets('Deterministic validation checks and sensitive guardrails',
      (WidgetTester tester) async {
    // 1. Phone validation
    const phoneField = FormFieldItem(
      label: 'Mobile number',
      help: '10-digit phone',
      hint: 'Phone',
      validationRules: [
        FormValidationRule(type: FormValidationType.required),
        FormValidationRule(type: FormValidationType.phone),
      ],
    );

    expect(phoneField.validate('', {}, 'en').isValid, isFalse);
    expect(phoneField.validate('12345', {}, 'en').isValid, isFalse);
    expect(phoneField.validate('9876543210', {}, 'en').isValid, isTrue);

    // 2. PAN validation
    const panField = FormFieldItem(
      label: 'PAN card number',
      help: 'PAN',
      hint: 'PAN',
      validationRules: [
        FormValidationRule(type: FormValidationType.required),
        FormValidationRule(type: FormValidationType.pan),
      ],
    );
    expect(panField.validate('INVALID', {}, 'en').isValid, isFalse);
    expect(panField.validate('ABCDE1234F', {}, 'en').isValid, isTrue);

    // 3. Aadhaar validation
    const aadhaarField = FormFieldItem(
      label: 'Aadhaar number',
      help: 'Aadhaar',
      hint: 'Aadhaar',
      validationRules: [
        FormValidationRule(type: FormValidationType.required),
        FormValidationRule(type: FormValidationType.aadhaar),
      ],
    );
    expect(aadhaarField.validate('1234', {}, 'en').isValid, isFalse);
    expect(aadhaarField.validate('123456789012', {}, 'en').isValid, isTrue);

    // 4. Sensitive Secret Guardrail
    expect(
      SensitiveSecretGuard.detectSecretLeak('My ATM PIN is 1234'),
      isNotNull,
    );
    expect(
      SensitiveSecretGuard.detectSecretLeak('Here is my netbanking password'),
      isNotNull,
    );
    expect(
      SensitiveSecretGuard.detectSecretLeak('Normal address No. 45 Bengaluru'),
      isNull,
    );
  });

  testWidgets('Draft review screen renders answers and trust banner',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sampleForm = formCatalogueList.first;
    final sampleAnswers = {
      sampleForm.fields[0].label: 'State Bank of India, Gandhinagar',
      sampleForm.fields[1].label: 'Asha Kumar',
      sampleForm.fields[2].label: '15/08/1995',
      sampleForm.fields[3].label: '9876543210',
    };

    await tester.pumpWidget(
      MaterialApp(
        home: DraftReviewScreen(
          form: sampleForm,
          answers: sampleAnswers,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Trust Banner
    expect(
      find.text('Draft Only — Not an Official Submission or Eligibility Guarantee'),
      findsOneWidget,
    );

    // Verify answers rendered
    expect(find.text('Asha Kumar'), findsOneWidget);
    expect(find.text('15/08/1995'), findsOneWidget);
    expect(find.text('Export & Submit Guide'), findsOneWidget);
  });

  testWidgets('Accessibility settings modal adjusts preferences on HomeScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FormSaathiApp());
    await tester.pumpAndSettle();

    // Navigate to Home
    final getStarted = find.text('Get Started');
    await tester.ensureVisible(getStarted);
    await tester.tap(getStarted);
    await tester.pumpAndSettle();

    // Open Accessibility Dialog from AppBar on HomeScreen
    final a11yButton = find.byTooltip('Accessibility Settings');
    expect(a11yButton, findsOneWidget);
    await tester.tap(a11yButton);
    await tester.pumpAndSettle();

    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('High Contrast Mode'), findsOneWidget);
    expect(find.text('Auto-read Questions Aloud'), findsOneWidget);

    // Toggle Dark Mode and High Contrast Mode
    final a11y = AccessibilityService.instance;
    expect(a11y.isDarkMode, isFalse);
    expect(a11y.isHighContrast, isFalse);

    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(3));

    await tester.tap(find.widgetWithText(SwitchListTile, 'Dark mode'));
    await tester.pumpAndSettle();
    expect(a11y.isDarkMode, isTrue);

    await tester.tap(find.widgetWithText(SwitchListTile, 'High Contrast Mode'));
    await tester.pumpAndSettle();
    expect(a11y.isHighContrast, isTrue);
  });

  testWidgets('Small-screen layout at 1.5x text scale renders without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await AccessibilityService.instance.setTextScale(1.5);
    await tester.pumpWidget(const FormSaathiApp());
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
    await tester.ensureVisible(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('FormSaathi'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Banking'), 200);
    expect(find.text('Banking'), findsOneWidget);
  });
}
