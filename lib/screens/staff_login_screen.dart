import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../services/accessibility_service.dart';
import '../services/appointment_service.dart';
import '../services/backend_config.dart';
import 'staff_dashboard_screen.dart';

/// Staff sign-in uses institution-provisioned Supabase Auth accounts.
class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final _nameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _locationController = TextEditingController();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  bool _registering = false;
  bool _awaitingOtp = false;
  bool _working = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _attemptLogin() async {
    await _sendLoginOtp();
  }

  Future<void> _createStaffAccount() async {
    if (_working) return;
    final name = _nameController.text.trim();
    final institution = _institutionController.text.trim();
    final location = _locationController.text.trim();
    final email = _emailController.text.trim();
    if ([name, institution, location, email].any((v) => v.isEmpty)) {
      setState(() => _error = t('Complete every profile field.'));
      return;
    }
    setState(() {
      _working = true;
      _error = null;
      _notice = null;
    });
    try {
      await AppointmentService.registerStaff(
        fullName: name,
        institution: institution,
        location: location,
        email: email,
      );
      if (!mounted) return;
      setState(() {
        _notice = t(
          'We sent a one-time code to your email. Enter it below to finish creating your staff profile.',
        );
        _awaitingOtp = true;
      });
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _sendLoginOtp() async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      await AppointmentService.sendStaffLoginOtp(
        _emailController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _awaitingOtp = true;
          _notice = t('Enter the one-time code sent to your work email.');
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      if (_registering) {
        await AppointmentService.verifyStaffSignupOtp(
          email: _emailController.text,
          token: _otpController.text,
        );
      } else {
        await AppointmentService.verifyStaffLoginOtp(
          email: _emailController.text,
          token: _otpController.text,
        );
      }
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const StaffDashboardScreen(),
          ),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    return message;
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([a11y, appLanguageNotifier]),
      builder: (context, _) {
        final high = a11y.isHighContrast;
        final dark = a11y.isDarkMode && !high;
        final background = high
            ? Colors.white
            : dark
            ? const Color(0xFF101817)
            : kPaper;
        final card = high
            ? const Color(0xFFF0F0F0)
            : dark
            ? const Color(0xFF1C2928)
            : Colors.white;
        final text = high
            ? Colors.black
            : dark
            ? const Color(0xFFE7F2F0)
            : kInk;
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: card,
            title: Text(
              t(_registering ? 'Create staff profile' : 'Staff sign in'),
              style: TextStyle(color: text, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Card(
                    color: card,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.support_agent_rounded,
                            size: 46,
                            color: kTeal,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            t(
                              _registering
                                  ? 'Staff registration'
                                  : 'Institution staff',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            t(
                              _registering
                                  ? 'Create a staff profile using your work details. Verify your email with a one-time code.'
                                  : 'Sign in with your staff email using a one-time code.',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: kMuted),
                          ),
                          if (!BackendConfig.isConfigured) ...[
                            const SizedBox(height: 14),
                            Text(
                              t(
                                'The shared appointment service has not been connected yet.',
                              ),
                              style: TextStyle(
                                color: Colors.red.shade800,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          if (_notice != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5F4EF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _notice!,
                                style: const TextStyle(color: kInk),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (_registering) ...[
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('Full name'),
                                prefixIcon: const Icon(Icons.person_outline),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _institutionController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('Bank or government office'),
                                prefixIcon: const Icon(
                                  Icons.account_balance_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _locationController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('Branch or office location'),
                                prefixIcon: const Icon(
                                  Icons.location_on_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: _registering
                                ? TextInputAction.next
                                : TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                            ],
                            decoration: InputDecoration(
                              labelText: t('Work email'),
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_awaitingOtp) ...[
                            TextField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              maxLength: 8,
                              decoration: InputDecoration(
                                labelText: t('Email verification code'),
                                prefixIcon: const Icon(
                                  Icons.verified_user_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: TextStyle(
                                color: Colors.red.shade800,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                              icon: _working
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      _registering
                                          ? Icons.person_add_alt_1_rounded
                                          : Icons.login_rounded,
                                    ),
                              label: Text(
                                t(
                                  _registering
                                      ? _awaitingOtp
                                          ? 'Verify and create staff profile'
                                          : 'Send verification code'
                                      : _awaitingOtp
                                      ? 'Verify and sign in'
                                      : 'Send sign-in code',
                                ),
                              ),
                              onPressed: _working || !BackendConfig.isConfigured
                                  ? null
                                  : _awaitingOtp
                                  ? _verifyOtp
                                  : _registering
                                  ? _createStaffAccount
                                  : _attemptLogin,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _working || _awaitingOtp
                                ? null
                                : () => setState(() {
                                    _registering = !_registering;
                                    _error = null;
                                    _notice = null;
                                  }),
                            child: Text(
                              t(
                                _registering
                                    ? 'Already registered? Sign in'
                                    : 'New staff member? Create a profile',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
