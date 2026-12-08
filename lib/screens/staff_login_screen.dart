import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../services/accessibility_service.dart';
import 'staff_dashboard_screen.dart';

/// Separate Staff Login screen with demo-only credentials.
///
/// Staff self-registration is intentionally disabled: in a live deployment,
/// staff accounts must be provisioned by an institution administrator through
/// an authenticated backend.
class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  static const _demoStaffId = 'staff-demo';
  static const _demoStaffCode = '1234';

  final _idController = TextEditingController();
  final _codeController = TextEditingController();
  bool _obscureCode = true;
  String? _error;

  @override
  void dispose() {
    _idController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _attemptLogin() {
    final id = _idController.text.trim();
    final code = _codeController.text;

    if (id != _demoStaffId || code != _demoStaffCode) {
      setState(() {
        _error = t('Demo login did not match. Try the sample ID and code.');
      });
      return;
    }

    setState(() => _error = null);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const StaffDashboardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
        final isHigh = a11y.isHighContrast;
        final isDark = a11y.isDarkMode && !isHigh;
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

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: cardColor,
            title: Text(
              t('Staff login (demo)'),
              style: TextStyle(color: textCol, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isHigh
                              ? const Color(0xFFFFF3CD)
                              : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isHigh
                                ? Colors.black
                                : const Color(0xFFF59E0B),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFFB45309),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                t(
                                  'Demo-only staff portal: No remote backend is configured, so slots and bookings stay on this device. Staff accounts cannot be self-created.',
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF78350F),
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Card(
                        color: cardColor,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.support_agent_rounded,
                                    color: primary,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      t('Staff demo access'),
                                      style: TextStyle(
                                        fontSize: 18 * a11y.textScale,
                                        fontWeight: FontWeight.bold,
                                        color: textCol,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _idController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: t('Demo staff ID'),
                                  prefixIcon: const Icon(Icons.badge_outlined),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _codeController,
                                obscureText: _obscureCode,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _attemptLogin(),
                                decoration: InputDecoration(
                                  labelText: t('Demo access code'),
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscureCode
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                    tooltip: _obscureCode
                                        ? 'Show code'
                                        : 'Hide code',
                                    onPressed: () => setState(
                                      () => _obscureCode = !_obscureCode,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${t('Demo ID')}: $_demoStaffId  ·  ${t('Code')}: $_demoStaffCode',
                                style: const TextStyle(
                                  color: kMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _error!,
                                  style: TextStyle(
                                    color: Colors.red.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              SizedBox(
                                height: 48,
                                child: FilledButton.icon(
                                  onPressed: _attemptLogin,
                                  icon: const Icon(Icons.login_rounded),
                                  label: Text(t('Enter demo staff mode')),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
