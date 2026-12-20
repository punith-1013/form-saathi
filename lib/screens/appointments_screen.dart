import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/accessibility_service.dart';
import '../services/appointment_service.dart';
import '../services/app_route_observer.dart';
import '../services/external_link_service.dart';
import 'staff_login_screen.dart';

/// Customer appointment booking, assistant slot recommendation, token tracking,
/// and official online portal checklist screen.
class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with RouteAware {
  static const _bankServices = <String>[
    'All services',
    'Account opening',
    'Cash deposit',
    'Cash withdrawal',
    'NEFT / RTGS / IMPS',
    'Loan enquiry',
    'Other bank service',
  ];
  static const _governmentServices = <String>[
    'All services',
    'Certificate or government form',
    'Aadhaar enrolment or update',
    'Application document check',
    'Other government service',
  ];

  final _searchController = TextEditingController();
  int _section = 0; // 0 = Customer Booking, 1 = Online Verification
  String _serviceType = 'Bank';
  String _selectedInstitution = 'All institutions';
  String _service = 'All services';
  bool _filterByDate = false;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String _verificationServiceId = 'karnataka_seva_sindhu_income_caste';
  List<Map<String, String>> _appointments = [];
  List<Map<String, String>> _availability = [];
  final Set<String> _checkedDocuments = {};
  bool _portalDone = false;
  bool _saving = false;
  String? _loadError;
  ModalRoute<dynamic>? _observedRoute;

  FormCatalogueItem get _verificationForm => formCatalogueList.firstWhere(
    (form) => form.id == _verificationServiceId,
    orElse: () => formCatalogueList.first,
  );

  List<FormCatalogueItem> get _publicForms =>
      formCatalogueList.where((form) => form.isPublicService).toList();

  @override
  void initState() {
    super.initState();
    _reloadAll();
    _loadPortalProgress();
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _observedRoute) {
      appRouteObserver.unsubscribe(this);
      _observedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    _reloadAll();
  }

  Future<void> _reloadAll() async {
    try {
      final bookings = await AppointmentService.loadAppointments();
      final slots = await AppointmentService.loadAvailability();
      if (!mounted) return;
      setState(() {
        _appointments = bookings;
        _availability = slots;
        _loadError = null;
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _loadError = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    }
  }

  Future<void> _loadPortalProgress() async {
    final done = await AppointmentService.portalStepDone(
      _verificationServiceId,
    );
    if (mounted) setState(() => _portalDone = done);
  }

  Future<void> _chooseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    var firstWeekday = today;
    while (firstWeekday.weekday == DateTime.saturday ||
        firstWeekday.weekday == DateTime.sunday) {
      firstWeekday = firstWeekday.add(const Duration(days: 1));
    }
    var initialDate = DateUtils.dateOnly(_date);
    if (initialDate.isBefore(firstWeekday) ||
        initialDate.weekday == DateTime.saturday ||
        initialDate.weekday == DateTime.sunday) {
      initialDate = firstWeekday;
    }
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
      selectableDayPredicate: (date) =>
          date.weekday != DateTime.saturday && date.weekday != DateTime.sunday,
    );
    if (selected != null) {
      setState(() {
        _date = selected;
        _filterByDate = true;
      });
    }
  }

  List<String> _availableInstitutionsForCurrentType() {
    final set = <String>{'All institutions'};
    for (final slot in _availability) {
      if (slot['serviceType'] == _serviceType &&
          AppointmentService.remainingSeats(slot, _appointments) > 0) {
        final inst = (slot['institution'] ?? '').trim();
        if (inst.isNotEmpty) set.add(inst);
      }
    }
    return set.toList();
  }

  Future<void> _requestSlotWithDialog(
    Map<String, String> slot, {
    String? titleOverride,
    String? subtitleNotice,
  }) async {
    final nameController = TextEditingController();
    final noteController = TextEditingController();
    String? validationError;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final slotDate = DateTime.tryParse(slot['date'] ?? '');
          final dateLabel = slotDate == null
              ? ''
              : MaterialLocalizations.of(context).formatMediumDate(slotDate);
          final seatsLeft = AppointmentService.remainingSeats(
            slot,
            _appointments,
          );

          return AlertDialog(
            title: Text(titleOverride ?? t('Confirm booking request')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitleNotice != null) ...[
                    Text(
                      subtitleNotice,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: kTeal,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    '${slot['institution']} · ${slot['location']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('${slot['service']}'),
                  Text('$dateLabel · ${slot['slot']} · ${slot['counter']}'),
                  Text('$seatsLeft ${t('places left')}'),
                  const SizedBox(height: 12),
                  Text(
                    t(
                      'Your name and visit note will be shared with authorized staff at this office to handle your request.',
                    ),
                    style: const TextStyle(color: kMuted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: t('Your name'),
                      hintText: t('e.g. Asha Kumar'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: t('Visit note (optional)'),
                      hintText: t('Do not enter OTP, PIN, CVV, or password'),
                    ),
                  ),
                  if (validationError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      validationError!,
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(t('Cancel')),
              ),
              FilledButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final note = noteController.text.trim();
                  if (name.isEmpty) {
                    setDialogState(
                      () => validationError = t('Please enter your name.'),
                    );
                    return;
                  }
                  final secret = SensitiveSecretGuard.detectSecretLeak(
                    '$name $note',
                  );
                  if (secret != null) {
                    setDialogState(() => validationError = secret);
                    return;
                  }
                  Navigator.pop(dialogContext, true);
                },
                child: Text(t('Confirm & request')),
              ),
            ],
          );
        },
      ),
    );

    final name = nameController.text.trim();
    final note = noteController.text.trim();
    nameController.dispose();
    noteController.dispose();

    if (confirmed != true) return;

    setState(() => _saving = true);
    try {
      final booking = await AppointmentService.requestPublishedSlot(
        slot,
        customerName: name,
        customerNote: note,
      );
      await _reloadAll();
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t('Booking request submitted')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${t('Request ID')}: ${booking['requestId']}'),
              const SizedBox(height: 6),
              Text(
                t(
                  'Status: Pending staff approval. Your queue number will appear once staff accepts your request.',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t(
                  'This request was sent to the participating institution through FormSaathi. It does not replace the institution’s official application or guarantee service.',
                ),
                style: const TextStyle(color: kMuted, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t('Close')),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openBookingAssistant() async {
    var timePref = 'Any';
    DateTime? preferredDate = _filterByDate ? _date : null;

    final recommended = await showDialog<Map<String, String>?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final candidate = AppointmentService.recommendBestSlot(
            availability: _availability,
            appointments: _appointments,
            serviceType: _serviceType,
            institution: _selectedInstitution == 'All institutions'
                ? null
                : _selectedInstitution,
            service: _service == 'All services' ? null : _service,
            preferredDate: preferredDate,
            timePreference: timePref,
          );
          final candidateDate = candidate == null
              ? null
              : DateTime.tryParse(candidate['date'] ?? '');
          final candidateDateLabel = candidateDate == null
              ? ''
              : MaterialLocalizations.of(context)
                    .formatMediumDate(candidateDate);

          return AlertDialog(
            title: Text(t('Slot recommendation assistant')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t(
                      'Finds the earliest published slot with open capacity. Never invents availability.',
                    ),
                    style: const TextStyle(color: kMuted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t('Preferred time of day'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: ['Any', 'Morning', 'Afternoon']
                        .map(
                          (pref) => ChoiceChip(
                            label: Text(t(pref)),
                            selected: timePref == pref,
                            onSelected: (_) =>
                                setDialogState(() => timePref = pref),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  if (candidate == null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        t(
                          'No published slot with available capacity matches these filters right now.',
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kMint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('Recommended available slot'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: kTeal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${candidate['institution']} · ${candidate['location']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('${candidate['service']}'),
                          Text(
                            '$candidateDateLabel · ${candidate['slot']} · ${candidate['counter']}',
                          ),
                          Text(
                            '${AppointmentService.remainingSeats(candidate, _appointments)} ${t('places left')}',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, null),
                child: Text(t('Close')),
              ),
              if (candidate != null)
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, candidate),
                  child: Text(t('Review & confirm slot')),
                ),
            ],
          );
        },
      ),
    );

    if (recommended != null && mounted) {
      await _requestSlotWithDialog(
        recommended,
        titleOverride: t('Confirm recommended slot'),
        subtitleNotice: t('Assistant recommendation based on open capacity:'),
      );
    }
  }

  Future<void> _rescheduleAppointment(Map<String, String> appointment) async {
    final openSlots = _availability.where((slot) {
      return slot['id'] != appointment['availabilityId'] &&
          AppointmentService.remainingSeats(slot, _appointments) > 0;
    }).toList();

    if (openSlots.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('No other published slots with available capacity right now.'),
          ),
        ),
      );
      return;
    }

    final chosen = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Choose another slot')),
        content: SizedBox(
          width: 420,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: openSlots.length,
            itemBuilder: (context, index) {
              final slot = openSlots[index];
              final date = DateTime.tryParse(slot['date'] ?? '');
              final dateLabel = date == null
                  ? ''
                  : MaterialLocalizations.of(context).formatMediumDate(date);
              final seats = AppointmentService.remainingSeats(
                slot,
                _appointments,
              );
              return Card(
                child: ListTile(
                  title: Text('${slot['institution']} · ${slot['service']}'),
                  subtitle: Text(
                    '$dateLabel · ${slot['slot']} · ${slot['counter']} · $seats ${t('places left')}',
                  ),
                  onTap: () => Navigator.pop(ctx, slot),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('Cancel')),
          ),
        ],
      ),
    );

    if (chosen == null) return;
    try {
      await AppointmentService.rescheduleBooking(
        appointment['requestId'] ?? appointment['token'] ?? '',
        chosen,
      );
      await _reloadAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('Appointment rescheduled and sent for staff approval.'),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  Future<void> _openPortal(String url) async {
    var opened = false;
    try {
      opened = await ExternalLinkService.open(url);
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: url));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('Portal link copied. Open it in your browser.')),
        ),
      );
    }
  }

  Future<void> _setPortalDone(bool value) async {
    await AppointmentService.setPortalStepDone(_verificationServiceId, value);
    if (mounted) setState(() => _portalDone = value);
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
            title: Text(
              t('Visit planning & online steps'),
              style: TextStyle(color: textCol, fontWeight: FontWeight.bold),
            ),
            backgroundColor: cardColor,
            actions: [
              IconButton(
                tooltip: t('Refresh slots'),
                onPressed: _reloadAll,
                icon: const Icon(Icons.refresh_rounded),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StaffLoginScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.support_agent_rounded, color: primary),
                label: Text(
                  t('Staff login'),
                  style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _reloadAll,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Text(
                    t(
                      'Plan your visit or prepare for an official online service.',
                    ),
                    style: const TextStyle(color: kMuted),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                        value: 0,
                        label: Text(t('Slots & tokens')),
                        icon: const Icon(Icons.event_available_outlined),
                      ),
                      ButtonSegment(
                        value: 1,
                        label: Text(t('Online verification')),
                        icon: const Icon(Icons.verified_user_outlined),
                      ),
                    ],
                    selected: {_section},
                    onSelectionChanged: (value) =>
                        setState(() => _section = value.first),
                  ),
                  const SizedBox(height: 16),
                  if (_section == 0 && _loadError != null)
                    _notice(
                      Icons.cloud_off_outlined,
                      'Shared appointment service unavailable',
                      '$_loadError. Refresh after the service is configured and connected.',
                    )
                  else if (_section == 0)
                    _buildBookingSection(cardColor, textCol, primary)
                  else
                    _buildOnlineSection(cardColor, textCol),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookingSection(Color cardColor, Color textCol, Color primary) {
    final institutions = _availableInstitutionsForCurrentType();
    if (!institutions.contains(_selectedInstitution)) {
      _selectedInstitution = 'All institutions';
    }
    final services = _serviceType == 'Bank'
        ? _bankServices
        : _governmentServices;
    if (!services.contains(_service)) {
      _service = 'All services';
    }

    final visitSlots = _availability.where((entry) {
      if (entry['serviceType'] != _serviceType) return false;
      if (_selectedInstitution != 'All institutions' &&
          entry['institution'] != _selectedInstitution) {
        return false;
      }
      if (_service != 'All services' && entry['service'] != _service) {
        return false;
      }
      if (_filterByDate) {
        final slotDate = DateTime.tryParse(entry['date'] ?? '');
        if (slotDate == null || !DateUtils.isSameDay(slotDate, _date)) {
          return false;
        }
      }
      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty &&
          !'${entry['institution']} ${entry['location']}'
              .toLowerCase()
              .contains(query)) {
        return false;
      }
      return AppointmentService.remainingSeats(entry, _appointments) > 0;
    }).toList();

    final dayLabel = MaterialLocalizations.of(context).formatMediumDate(_date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _notice(
          Icons.people_alt_outlined,
          'Published appointment slots',
          'Slots are shared with customers after authorized staff publish them. A request is confirmed only after staff approval.',
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _serviceType,
          decoration: InputDecoration(labelText: t('Service provider')),
          items: ['Bank', 'Government service center']
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: Text(t(value))),
              )
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _serviceType = value;
              _selectedInstitution = 'All institutions';
              _service = 'All services';
            });
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _selectedInstitution,
          decoration: InputDecoration(labelText: t('Branch or office')),
          items: institutions
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: Text(t(value))),
              )
              .toList(),
          onChanged: (value) => setState(
            () => _selectedInstitution = value ?? 'All institutions',
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _service,
          decoration: InputDecoration(labelText: t('What do you need to do?')),
          items: services
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: Text(t(value))),
              )
              .toList(),
          onChanged: (value) =>
              setState(() => _service = value ?? 'All services'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _chooseDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(
                  _filterByDate
                      ? '${t('Date')}: $dayLabel'
                      : t('Filter by date (Any)'),
                ),
              ),
            ),
            if (_filterByDate) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: t('Show all dates'),
                onPressed: () => setState(() => _filterByDate = false),
                icon: const Icon(Icons.clear_rounded),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            labelText: t('Search institution or area'),
            prefixIcon: const Icon(Icons.search_rounded),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _openBookingAssistant,
          icon: Icon(Icons.assistant_rounded, color: primary),
          label: Text(t('Recommend a slot (Assistant)')),
        ),
        const SizedBox(height: 18),
        Text(
          t('Available published slots'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textCol,
          ),
        ),
        const SizedBox(height: 8),
        if (visitSlots.isEmpty)
          Text(
            t(
              'No open slots are currently published for this selection. Staff can publish slots in Staff login.',
            ),
            style: const TextStyle(color: kMuted),
          )
        else
          ...visitSlots.map(
            (slot) => _customerSlotCard(slot, cardColor, textCol),
          ),
        const SizedBox(height: 20),
        Text(
          t('My appointments & tokens'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textCol,
          ),
        ),
        const SizedBox(height: 8),
        if (_appointments.isEmpty)
          Text(
            t('Your appointment requests and tokens will appear here.'),
            style: const TextStyle(color: kMuted),
          )
        else
          ..._appointments.reversed.map(
            (a) => _appointmentCard(a, cardColor, textCol, primary),
          ),
      ],
    );
  }

  Widget _customerSlotCard(
    Map<String, String> slot,
    Color cardColor,
    Color textCol,
  ) {
    final slotDate = DateTime.tryParse(slot['date'] ?? '');
    final dateLabel = slotDate == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(slotDate);
    final seatsLeft = AppointmentService.remainingSeats(slot, _appointments);

    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              slot['institution'] ?? '',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: textCol,
              ),
            ),
            Text('${slot['location']} · $dateLabel'),
            Text(
              '${slot['service']} · ${slot['slot']} · ${t(slot['counter'] ?? 'Counter 1')}',
            ),
            Text('$seatsLeft ${t('places left')}'),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving || seatsLeft == 0
                    ? null
                    : () => _requestSlotWithDialog(slot),
                icon: const Icon(Icons.confirmation_num_outlined),
                label: Text(t('Request this slot')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appointmentCard(
    Map<String, String> appointment,
    Color cardColor,
    Color textCol,
    Color primary,
  ) {
    final parsedDate = DateTime.tryParse(appointment['date'] ?? '');
    final dateText = parsedDate == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(parsedDate);
    final status = appointment['status'] ?? AppointmentService.statusPending;
    final token = appointment['token'] ?? '';
    final declineReason = appointment['declineReason'] ?? '';
    final canCancel =
        status == AppointmentService.statusPending ||
        status == AppointmentService.statusBooked;
    final canReschedule =
        canCancel || status == AppointmentService.statusDeclined;

    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.confirmation_number_outlined, color: primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    token.isNotEmpty
                        ? '${t('Token')}: $token'
                        : '${t('Request')}: ${appointment['requestId'] ?? ''}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textCol,
                    ),
                  ),
                ),
                Chip(label: Text(t(status))),
              ],
            ),
            if ((appointment['customerName'] ?? '').isNotEmpty)
              Text(
                appointment['customerName']!,
                style: TextStyle(fontWeight: FontWeight.w600, color: textCol),
              ),
            Text('${appointment['service']} · ${appointment['institution']}'),
            Text(
              '${appointment['location']} · $dateText · ${appointment['slot']} · ${appointment['counter']}',
            ),
            if (status == AppointmentService.statusPending)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  t(
                    'Waiting for staff approval. Your queue number will appear once accepted.',
                  ),
                  style: const TextStyle(color: kMuted, fontSize: 12),
                ),
              ),
            if (status == AppointmentService.statusDeclined)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  declineReason.isEmpty
                      ? t(
                          'Declined by staff. Please choose another available slot.',
                        )
                      : declineReason,
                  style: TextStyle(
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ),
            if (token.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  t(
                    'FormSaathi queue number. Confirm acceptance and visit details with the institution.',
                  ),
                  style: const TextStyle(color: kMuted, fontSize: 12),
                ),
              ),
            if (canCancel || canReschedule) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (canReschedule)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _rescheduleAppointment(appointment),
                        icon: const Icon(
                          Icons.edit_calendar_outlined,
                          size: 18,
                        ),
                        label: Text(
                          status == AppointmentService.statusDeclined
                              ? t('Choose another slot')
                              : t('Reschedule'),
                        ),
                      ),
                    ),
                  if (canReschedule && canCancel) const SizedBox(width: 8),
                  if (canCancel)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        onPressed: () async {
                          try {
                            await AppointmentService.cancel(
                              appointment['requestId'] ??
                                  appointment['token'] ??
                                  '',
                            );
                            await _reloadAll();
                          } catch (error) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    error.toString().replaceFirst(
                                      'Exception: ',
                                      '',
                                    ),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: Text(t('Cancel')),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOnlineSection(Color cardColor, Color textCol) {
    final forms = _publicForms;
    final docs = _verificationForm.documents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _notice(
          Icons.verified_user_outlined,
          'Online checks need official systems',
          'FormSaathi can prepare your checklist and open an official portal. Only that bank or government portal can verify identity or accept an application. Some services still require originals, biometrics, a signature, or an in-person visit.',
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _verificationServiceId,
          decoration: InputDecoration(
            labelText: t('Choose a government service'),
          ),
          items: forms
              .map(
                (form) => DropdownMenuItem(
                  value: form.id,
                  child: Text(t(form.title)),
                ),
              )
              .toList(),
          onChanged: (value) async {
            if (value == null) return;
            setState(() {
              _verificationServiceId = value;
              _checkedDocuments.clear();
              _portalDone = false;
            });
            await _loadPortalProgress();
          },
        ),
        const SizedBox(height: 12),
        Text(
          t('Prepare these documents'),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: textCol,
          ),
        ),
        ...docs.map((document) {
          final selected = _checkedDocuments.contains(document.name);
          return CheckboxListTile(
            value: selected,
            contentPadding: EdgeInsets.zero,
            title: Text(t(document.name)),
            subtitle: Text(t(document.note)),
            onChanged: (value) => setState(() {
              if (value == true) {
                _checkedDocuments.add(document.name);
              } else {
                _checkedDocuments.remove(document.name);
              }
            }),
          );
        }),
        const SizedBox(height: 8),
        _portalCard(
          title: 'Karnataka Seva One',
          subtitle: 'Government of Karnataka service portal',
          url: 'https://sevaone.karnataka.gov.in/services/',
          cardColor: cardColor,
        ),
        _portalCard(
          title: 'UIDAI appointment booking',
          subtitle: 'Aadhaar appointment and update services',
          url: 'https://bookappointment.uidai.gov.in/',
          cardColor: cardColor,
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _portalDone,
          contentPadding: EdgeInsets.zero,
          title: Text(t('I completed the step on the official portal')),
          subtitle: Text(
            t(
              'This is your own progress note. FormSaathi cannot see or confirm the portal result.',
            ),
          ),
          onChanged: (value) => _setPortalDone(value == true),
        ),
        const SizedBox(height: 6),
        Text(
          t(
            'For bank verification, use your bank’s official app or website. FormSaathi never asks for your OTP, PIN, CVV, or password.',
          ),
          style: const TextStyle(color: kMuted),
        ),
      ],
    );
  }

  Widget _portalCard({
    required String title,
    required String subtitle,
    required String url,
    required Color cardColor,
  }) {
    return Card(
      color: cardColor,
      child: ListTile(
        leading: const Icon(Icons.open_in_new_rounded, color: kTeal),
        title: Text(t(title)),
        subtitle: Text(t(subtitle)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () => _openPortal(url),
      ),
    );
  }

  Widget _notice(IconData icon, String title, String body) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFE5F4EF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: kTeal),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t(title),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Text(t(body)),
            ],
          ),
        ),
      ],
    ),
  );
}
