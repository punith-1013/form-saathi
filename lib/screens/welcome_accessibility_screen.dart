import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../services/accessibility_service.dart';
import 'home_screen.dart';

/// First-time onboarding / accessibility welcome screen.
class WelcomeAccessibilityScreen extends StatelessWidget {
  const WelcomeAccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
        final isKn = appLanguageNotifier.value == 'kn';
        final isHigh = a11y.isHighContrast;
        final bg = isHigh ? Colors.white : kPaper;
        final textCol = isHigh ? Colors.black : kInk;
        final primary = isHigh ? kHighContrastPrimary : kTeal;

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Logo / Icon header
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: kMint,
                        shape: BoxShape.circle,
                        border: isHigh
                            ? Border.all(color: Colors.black, width: 2)
                            : null,
                      ),
                      child: Icon(
                        Icons.volunteer_activism_rounded,
                        color: primary,
                        size: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title & Subtitle
                  Text(
                    t('Welcome to FormSaathi'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26 * a11y.textScale,
                      fontWeight: FontWeight.bold,
                      color: textCol,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'Your friendly bilingual assistant for banking and public-service forms in Karnataka',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14 * a11y.textScale,
                      color: isHigh ? Colors.black87 : kMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Language Selection
                  Card(
                    color: isHigh ? const Color(0xFFF0F0F0) : Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('Choose your preferred language'),
                            style: TextStyle(
                              fontSize: 15 * a11y.textScale,
                              fontWeight: FontWeight.bold,
                              color: textCol,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildLanguageOption(
                                  label: 'English',
                                  code: 'en',
                                  isSelected: !isKn,
                                  primary: primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildLanguageOption(
                                  label: 'ಕನ್ನಡ',
                                  code: 'kn',
                                  isSelected: isKn,
                                  primary: primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick Accessibility Preferences Card
                  Card(
                    color: isHigh ? const Color(0xFFF0F0F0) : Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.accessibility_new_rounded,
                                color: primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                t('Accessibility Settings'),
                                style: TextStyle(
                                  fontSize: 16 * a11y.textScale,
                                  fontWeight: FontWeight.bold,
                                  color: textCol,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Text Size
                          Text(
                            t('Text Size'),
                            style: TextStyle(
                              fontSize: 13 * a11y.textScale,
                              fontWeight: FontWeight.w600,
                              color: textCol,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildSizeButton(
                                1.0,
                                isKn ? '೧೦೦%' : '100%',
                                a11y,
                                primary,
                              ),
                              const SizedBox(width: 8),
                              _buildSizeButton(
                                1.25,
                                isKn ? '೧೨೫%' : '125%',
                                a11y,
                                primary,
                              ),
                              const SizedBox(width: 8),
                              _buildSizeButton(
                                1.5,
                                isKn ? '೧೫೦%' : '150%',
                                a11y,
                                primary,
                              ),
                            ],
                          ),
                          const Divider(height: 24),

                          // High Contrast
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              t('High Contrast Mode'),
                              style: TextStyle(
                                fontSize: 14 * a11y.textScale,
                                fontWeight: FontWeight.w600,
                                color: textCol,
                              ),
                            ),
                            value: a11y.isHighContrast,
                            activeThumbColor: primary,
                            onChanged: (val) => a11y.setHighContrast(val),
                          ),

                          // Auto Read Aloud
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              t('Auto-read Questions Aloud'),
                              style: TextStyle(
                                fontSize: 14 * a11y.textScale,
                                fontWeight: FontWeight.w600,
                                color: textCol,
                              ),
                            ),
                            value: a11y.autoReadQuestions,
                            activeThumbColor: primary,
                            onChanged: (val) => a11y.setAutoReadQuestions(val),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Get Started CTA
                  Semantics(
                    button: true,
                    label: t('Get Started'),
                    child: SizedBox(
                      height: 54, // Min 48dp+
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const HomeScreen(),
                            ),
                          );
                        },
                        child: Text(
                          t('Get Started'),
                          style: TextStyle(
                            fontSize: 16 * a11y.textScale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption({
    required String label,
    required String code,
    required bool isSelected,
    required Color primary,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Select $label language',
      child: SizedBox(
        height: 48,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: isSelected ? primary : Colors.transparent,
            foregroundColor: isSelected ? Colors.white : Colors.black87,
            side: BorderSide(
              color: isSelected ? primary : Colors.grey.shade400,
              width: isSelected ? 2 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => appLanguageNotifier.value = code,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildSizeButton(
    double scale,
    String label,
    AccessibilityService a11y,
    Color primary,
  ) {
    final isSelected = (a11y.textScale - scale).abs() < 0.05;
    return Expanded(
      child: SizedBox(
        height: 48,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: isSelected ? primary : Colors.transparent,
            foregroundColor: isSelected ? Colors.white : Colors.black87,
            side: BorderSide(
              color: isSelected ? primary : Colors.grey.shade400,
              width: isSelected ? 2 : 1,
            ),
          ),
          onPressed: () => a11y.setTextScale(scale),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
