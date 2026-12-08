import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import 'storage_service.dart';

/// Centralized state management for app-wide accessibility features.
class AccessibilityService extends ChangeNotifier {
  AccessibilityService._();
  static final AccessibilityService instance = AccessibilityService._();

  double _textScale = 1.0;
  bool _isHighContrast = false;
  bool _isDarkMode = false;
  bool _autoReadQuestions = false;
  bool _isInitialized = false;

  double get textScale => _textScale;
  bool get isHighContrast => _isHighContrast;
  bool get isDarkMode => _isDarkMode;
  bool get autoReadQuestions => _autoReadQuestions;
  bool get isInitialized => _isInitialized;

  /// Initializes accessibility settings from local storage.
  Future<void> init() async {
    if (_isInitialized) return;
    _textScale = await StorageService.loadTextScale();
    _isHighContrast = await StorageService.loadHighContrast();
    _isDarkMode = await StorageService.loadDarkMode();
    _autoReadQuestions = await StorageService.loadAutoReadTts();
    _isInitialized = true;
    notifyListeners();
  }

  /// Updates text scaling factor (1.0 = 100%, 1.25 = 125%, 1.50 = 150%).
  Future<void> setTextScale(double scale) async {
    if (_textScale == scale) return;
    _textScale = scale;
    notifyListeners();
    await StorageService.saveTextScale(scale);
  }

  /// Toggles high-contrast theme.
  Future<void> setHighContrast(bool enabled) async {
    if (_isHighContrast == enabled) return;
    _isHighContrast = enabled;
    notifyListeners();
    await StorageService.saveHighContrast(enabled);
  }

  Future<void> setDarkMode(bool enabled) async {
    if (_isDarkMode == enabled) return;
    _isDarkMode = enabled;
    notifyListeners();
    await StorageService.saveDarkMode(enabled);
  }

  /// Toggles automatic TTS reading of questions on step navigation.
  Future<void> setAutoReadQuestions(bool enabled) async {
    if (_autoReadQuestions == enabled) return;
    _autoReadQuestions = enabled;
    notifyListeners();
    await StorageService.saveAutoReadTts(enabled);
  }

  /// Generates the active ThemeData with minimum 48x48 touch targets and high-contrast support.
  ThemeData buildTheme() {
    final darkMode = _isDarkMode && !_isHighContrast;
    final primaryColor = _isHighContrast
        ? kHighContrastPrimary
        : darkMode
        ? const Color(0xFF72D8CB)
        : kTeal;
    final surfaceColor = _isHighContrast
        ? kHighContrastSurface
        : darkMode
        ? const Color(0xFF1C2928)
        : Colors.white;
    final backgroundColor = _isHighContrast
        ? kHighContrastBackground
        : darkMode
        ? const Color(0xFF101817)
        : kPaper;
    final textColor = _isHighContrast
        ? kHighContrastText
        : darkMode
        ? const Color(0xFFE7F2F0)
        : kInk;

    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _ReducedMotionAwarePageTransitionsBuilder(),
          TargetPlatform.iOS: _ReducedMotionAwarePageTransitionsBuilder(),
          TargetPlatform.windows: _ReducedMotionAwarePageTransitionsBuilder(),
          TargetPlatform.macOS: _ReducedMotionAwarePageTransitionsBuilder(),
          TargetPlatform.linux: _ReducedMotionAwarePageTransitionsBuilder(),
        },
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: primaryColor,
        surface: surfaceColor,
        onSurface: textColor,
        brightness: darkMode ? Brightness.dark : Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundColor,
      // Enforce minimum 48x48dp touch targets across all Material buttons
      materialTapTargetSize: MaterialTapTargetSize.padded,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: _isHighContrast
                ? const BorderSide(color: Colors.black, width: 2)
                : BorderSide.none,
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          foregroundColor: textColor,
          side: BorderSide(
            color: _isHighContrast ? Colors.black : primaryColor,
            width: _isHighContrast ? 2.0 : 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _isHighContrast
                ? Colors.black
                : darkMode
                ? const Color(0xFF435451)
                : const Color(0xFFCCD7D4),
            width: _isHighContrast ? 2.0 : 1.0,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _isHighContrast
                ? Colors.black
                : darkMode
                ? const Color(0xFF435451)
                : const Color(0xFFCCD7D4),
            width: _isHighContrast ? 2.0 : 1.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primaryColor,
            width: _isHighContrast ? 2.5 : 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: _isHighContrast ? 3 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: _isHighContrast
              ? const BorderSide(color: Colors.black, width: 1.5)
              : BorderSide.none,
        ),
      ),
    );
  }
}

/// Subtle fade + slight vertical slide page transition that automatically
/// disables motion when the OS or Accessibility settings request reduced motion.
class _ReducedMotionAwarePageTransitionsBuilder extends PageTransitionsBuilder {
  const _ReducedMotionAwarePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
