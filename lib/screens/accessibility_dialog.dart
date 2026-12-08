import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../services/accessibility_service.dart';

/// Modal dialog allowing users to configure text scale, high contrast, and auto-TTS.
class AccessibilitySettingsDialog extends StatefulWidget {
  const AccessibilitySettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AccessibilitySettingsDialog(),
    );
  }

  @override
  State<AccessibilitySettingsDialog> createState() =>
      _AccessibilitySettingsDialogState();
}

class _AccessibilitySettingsDialogState
    extends State<AccessibilitySettingsDialog> {
  final _service = AccessibilityService.instance;

  @override
  Widget build(BuildContext context) {
    final isKn = appLanguageNotifier.value == 'kn';

    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final isHigh = _service.isHighContrast;
        final isDark = _service.isDarkMode && !isHigh;
        final bg = isHigh
            ? Colors.white
            : isDark
            ? const Color(0xFF101817)
            : kPaper;
        final cardColor = isHigh
            ? const Color(0xFFF0F0F0)
            : isDark
            ? const Color(0xFF1C2928)
            : Colors.white;
        final textCol = isHigh
            ? Colors.black
            : isDark
            ? const Color(0xFFE7F2F0)
            : kInk;
        final primary = isHigh
            ? kHighContrastPrimary
            : isDark
            ? const Color(0xFF72D8CB)
            : kTeal;

        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: isHigh ? Border.all(color: Colors.black, width: 2) : null,
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    header: true,
                    child: Row(
                      children: [
                        Icon(
                          Icons.accessibility_new_rounded,
                          color: primary,
                          size: 28,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          t('Accessibility Settings'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textCol,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: t('Close'),
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: t('Close'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Text Size Options
              Card(
                color: cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('Text Size'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textCol,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildSizeChip(
                            1.0,
                            isKn ? '೧೦೦% (ಸಾಮಾನ್ಯ)' : '100% (Default)',
                          ),
                          const SizedBox(width: 8),
                          _buildSizeChip(
                            1.25,
                            isKn ? '೧೨೫% (ದೊಡ್ಡದು)' : '125% (Large)',
                          ),
                          const SizedBox(width: 8),
                          _buildSizeChip(
                            1.5,
                            isKn ? '೧೫೦% (ಅತಿ ದೊಡ್ಡ)' : '150% (X-Large)',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isKn ? 'ಮಾದರಿ ಪಠ್ಯ: FormSaathi ನಿಮ್ಮ ಫಾರ್ಮ್ ಸಂಗಾತಿ.' : 'Sample Text: FormSaathi makes public forms easy.',
                        style: TextStyle(
                          fontSize: 14 * _service.textScale,
                          color: textCol,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Card(
                color: cardColor,
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  secondary: Icon(
                    _service.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: primary,
                  ),
                  title: Text(
                    isKn ? 'ಡಾರ್ಕ್ ಮೋಡ್' : 'Dark mode',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: textCol,
                    ),
                  ),
                  subtitle: Text(
                    isKn
                        ? 'ಗಾಢ ಅಥವಾ ಬೆಳಕು ವಿನ್ಯಾಸ ಆಯ್ಕೆಮಾಡಿ'
                        : 'Choose a darker screen appearance',
                    style: TextStyle(
                      fontSize: 13,
                      color: isHigh ? Colors.black87 : kMuted,
                    ),
                  ),
                  value: _service.isDarkMode,
                  activeThumbColor: primary,
                  onChanged: (value) => _service.setDarkMode(value),
                ),
              ),
              const SizedBox(height: 12),

              // High Contrast Switch
              Card(
                color: cardColor,
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  title: Text(
                    t('High Contrast Mode'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: textCol,
                    ),
                  ),
                  subtitle: Text(
                    t('Easier to read with dark text and sharp outlines'),
                    style: TextStyle(
                      fontSize: 13,
                      color: isHigh ? Colors.black87 : kMuted,
                    ),
                  ),
                  value: _service.isHighContrast,
                  activeThumbColor: primary,
                  onChanged: (val) => _service.setHighContrast(val),
                ),
              ),
              const SizedBox(height: 12),

              // Auto-Read Questions (TTS) Switch
              Card(
                color: cardColor,
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  title: Text(
                    t('Auto-read Questions Aloud'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: textCol,
                    ),
                  ),
                  subtitle: Text(
                    t(
                      'Automatically speak question text when arriving on each step',
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: isHigh ? Colors.black87 : kMuted,
                    ),
                  ),
                  value: _service.autoReadQuestions,
                  activeThumbColor: primary,
                  onChanged: (val) => _service.setAutoReadQuestions(val),
                ),
              ),
              const SizedBox(height: 18),

              // Done button
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(t('Close')),
              ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSizeChip(double scale, String label) {
    final isSelected = (_service.textScale - scale).abs() < 0.05;
    final primary = _service.isHighContrast ? kHighContrastPrimary : kTeal;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '$label text size',
        child: SizedBox(
          height: 48, // Minimum 48dp touch target
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              backgroundColor: isSelected ? primary : Colors.transparent,
              foregroundColor: isSelected
                  ? Colors.white
                  : (_service.isDarkMode && !_service.isHighContrast
                        ? Colors.white
                        : Colors.black87),
              side: BorderSide(
                color: isSelected ? primary : Colors.grey.shade400,
                width: isSelected ? 2 : 1,
              ),
            ),
            onPressed: () => _service.setTextScale(scale),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
