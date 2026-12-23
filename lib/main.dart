import 'package:material_ui/material_ui.dart';

import 'data/form_catalogue_data.dart';
import 'screens/welcome_accessibility_screen.dart';
import 'services/app_route_observer.dart';
import 'services/backend_config.dart';
import 'services/accessibility_service.dart';
import 'services/storage_service.dart';

// Re-export core modules for clean architecture and backward compatibility
export 'data/form_catalogue_data.dart';
export 'models/form_catalogue_model.dart';
export 'services/accessibility_service.dart';
export 'services/appointment_service.dart';
export 'services/external_link_service.dart';
export 'services/bank_lookup_service.dart';
export 'services/ocr_service.dart';
export 'services/pdf_export_service.dart';
export 'services/storage_service.dart';
export 'services/voice_service.dart';
export 'screens/accessibility_dialog.dart';
export 'screens/appointments_screen.dart';
export 'screens/assistant_chat_screen.dart';
export 'screens/bank_branch_picker_dialog.dart';
export 'screens/conversation_flow_screen.dart';
export 'screens/draft_review_screen.dart';
export 'screens/export_submit_screen.dart';
export 'screens/form_overview_screen.dart';
export 'screens/guided_form_scan_screen.dart';
export 'screens/home_screen.dart';
export 'screens/privacy_help_screen.dart';
export 'screens/staff_dashboard_screen.dart';
export 'screens/staff_login_screen.dart';
export 'screens/welcome_accessibility_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendConfig.initialize();
  await AccessibilityService.instance.init();
  final savedLang = await StorageService.loadLanguage();
  appLanguageNotifier.value = savedLang;

  runApp(const FormSaathiApp());
}

/// Root widget of FormSaathi with dynamic accessibility scaling,
/// high contrast support, and bilingual routing.
class FormSaathiApp extends StatelessWidget {
  const FormSaathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
        final theme = a11y.buildTheme();

        return MaterialApp(
          title: 'FormSaathi',
          debugShowCheckedModeBanner: false,
          navigatorObservers: [appRouteObserver],
          theme: theme,
          builder: (context, child) {
            // Apply app-wide user configurable text scale factor
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(a11y.textScale)),
              child: child!,
            );
          },
          home: const WelcomeAccessibilityScreen(),
        );
      },
    );
  }
}
