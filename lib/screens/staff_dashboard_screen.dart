import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../services/accessibility_service.dart';
import '../services/appointment_service.dart';

/// Staff dashboard for publishing shared slots and managing booking requests.
class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  static const _slots = <String>[
    '09:00–10:00',
    '10:00–11:00',
    '11:00–12:00',
    '12:00–13:00',
    '14:00–15:00',
    '15:00–16:00',
  ];
  static const _bankServices = <String>[
    'Account opening',
    'Cash deposit',
    'Cash withdrawal',
    'NEFT / RTGS / IMPS',
    'Loan enquiry',
    'Other bank service',
  ];
  static const _governmentServices = <String>[
    'Certificate or government form',
    'Aadhaar enrolment or update',
    'Application document check',
    'Other government service',
  ];

  final _institutionController = TextEditingController();
  final _locationController = TextEditingController();
  final _capacityController = TextEditingController(text: '8');

  String _serviceType = 'Bank';
  String _service = _bankServices.first;
  String _selectedSlot = _slots.first;
  String _publishCounter = 'Counter 1';
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  List<Map<String, String>> _appointments = [];
  List<Map<String, String>> _availability = [];
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _reloadAll();
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _reloadAll() async {
    try {
      final membership = await AppointmentService.currentStaffMembership();
      final slots = await AppointmentService.loadAvailability();
      final bookings = await AppointmentService.loadAppointments();
      if (!mounted) return;
      setState(() {
        if (_institutionController.text.isEmpty) {
          _institutionController.text =
              '${membership?['institution_name'] ?? ''}';
        }
        if (_locationController.text.isEmpty) {
          _locationController.text = '${membership?['default_location'] ?? ''}';
        }
        final institution = '${membership?['institution_name'] ?? ''}'
            .toLowerCase();
        _availability = slots
            .where((slot) => slot['institution']?.toLowerCase() == institution)
            .toList();
        _appointments = bookings
            .where(
              (booking) => booking['institution']?.toLowerCase() == institution,
            )
            .toList();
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

  void _showActionError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
    );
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
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _publishSlot() async {
    final capacity = int.tryParse(_capacityController.text.trim());
    if (_institutionController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty ||
        capacity == null ||
        capacity < 1 ||
        capacity > 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('Enter an office, area and a capacity from 1 to 200.'),
          ),
        ),
      );
      return;
    }

    final duplicate = _availability.any(
      (slot) =>
          slot['serviceType'] == _serviceType &&
          slot['service'] == _service &&
          slot['institution']?.toLowerCase() ==
              _institutionController.text.trim().toLowerCase() &&
          slot['location']?.toLowerCase() ==
              _locationController.text.trim().toLowerCase() &&
          slot['slot'] == _selectedSlot &&
          slot['counter'] == _publishCounter &&
          DateUtils.isSameDay(DateTime.tryParse(slot['date'] ?? ''), _date),
    );
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('This slot is already published.'))),
      );
      return;
    }

    try {
      await AppointmentService.publishAvailability(
        serviceType: _serviceType,
        service: _service,
        institution: _institutionController.text.trim(),
        location: _locationController.text.trim(),
        date: _date,
        slot: _selectedSlot,
        counter: _publishCounter,
        capacity: capacity,
      );
      await _reloadAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('Slot published for customer view.'))),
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

  Future<void> _editSlotCapacity(Map<String, String> slot) async {
    final controller = TextEditingController(text: slot['capacity'] ?? '8');
    final updated = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Update slot capacity')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: t('Places')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('Cancel')),
          ),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(controller.text.trim());
              if (val != null && val >= 1 && val <= 200) {
                Navigator.pop(ctx, val);
              }
            },
            child: Text(t('Save')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated == null) return;
    try {
      await AppointmentService.updateAvailabilityCapacity(
        slot['id'] ?? '',
        updated,
      );
      await _reloadAll();
    } catch (error) {
      _showActionError(error);
    }
  }

  Future<void> _declineRequest(Map<String, String> booking) async {
    final reasonController = TextEditingController(
      text: 'This slot is unavailable. Please choose another available slot.',
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Decline booking request')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t(
                'Explain why this request is declined so the customer knows to choose another slot:',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(labelText: t('Reason for customer')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('Decline')),
          ),
        ],
      ),
    );
    final reason = reasonController.text;
    reasonController.dispose();
    if (confirmed != true) return;
    try {
      await AppointmentService.declineBookingRequest(
        booking['requestId'] ?? '',
        reason: reason,
      );
      await _reloadAll();
    } catch (error) {
      _showActionError(error);
    }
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

        final options = _serviceType == 'Bank'
            ? _bankServices
            : _governmentServices;
        final pendingRequests = _appointments
            .where((a) => a['status'] == AppointmentService.statusPending)
            .toList();
        final activeQueue =
            _appointments
                .where(
                  (a) =>
                      a['status'] == AppointmentService.statusBooked ||
                      a['status'] == AppointmentService.statusArrived ||
                      a['status'] == AppointmentService.statusCalled ||
                      a['status'] == AppointmentService.statusCompleted,
                )
                .toList()
              ..sort((a, b) => (a['token'] ?? '').compareTo(b['token'] ?? ''));

        final dateLabel = MaterialLocalizations.of(context)
            .formatMediumDate(_date);

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: cardColor,
            title: Text(
              t('Staff dashboard'),
              style: TextStyle(color: textCol, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded),
                tooltip: t('Sign out'),
                onPressed: () async {
                  await AppointmentService.signOutStaff();
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _reloadAll,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isHigh ? const Color(0xFFF0F0F0) : kMint,
                      borderRadius: BorderRadius.circular(14),
                      border: isHigh
                          ? Border.all(color: Colors.black, width: 1.5)
                          : null,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.admin_panel_settings_outlined,
                          color: primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t('Authorized staff desk'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: textCol,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t(
                                  'Published slots and booking requests are shared with customers and authorized staff for this institution.',
                                ),
                                style: TextStyle(
                                  fontSize: 12.5 * a11y.textScale,
                                  color: textCol,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_loadError != null) ...[
                    Text(
                      _loadError!,
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 1. PENDING REQUESTS
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t('Pending booking requests'),
                          style: TextStyle(
                            fontSize: 18 * a11y.textScale,
                            fontWeight: FontWeight.bold,
                            color: textCol,
                          ),
                        ),
                      ),
                      if (pendingRequests.isNotEmpty)
                        Chip(
                          label: Text('${pendingRequests.length}'),
                          backgroundColor: const Color(0xFFFEF3C7),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (pendingRequests.isEmpty)
                    Text(
                      t('No pending requests right now.'),
                      style: const TextStyle(color: kMuted),
                    )
                  else
                    ...pendingRequests.map(
                      (req) => _buildPendingRequestCard(
                        req,
                        cardColor: cardColor,
                        textCol: textCol,
                      ),
                    ),
                  const SizedBox(height: 20),

                  // 2. ACTIVE TOKEN QUEUE
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t('Token queue'),
                          style: TextStyle(
                            fontSize: 18 * a11y.textScale,
                            fontWeight: FontWeight.bold,
                            color: textCol,
                          ),
                        ),
                      ),
                      Text(
                        '${activeQueue.where((a) => a['status'] != AppointmentService.statusCompleted).length} ${t('open')}',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (activeQueue.isEmpty)
                    Text(
                      t('Accepted bookings and tokens will appear here.'),
                      style: const TextStyle(color: kMuted),
                    )
                  else
                    ...activeQueue.map(
                      (booking) => _buildQueueCard(
                        booking,
                        cardColor: cardColor,
                        textCol: textCol,
                        primary: primary,
                      ),
                    ),
                  const SizedBox(height: 22),

                  // 3. PUBLISH NEW SLOT
                  Text(
                    t('Publish a visit slot'),
                    style: TextStyle(
                      fontSize: 18 * a11y.textScale,
                      fontWeight: FontWeight.bold,
                      color: textCol,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _serviceType,
                    decoration: InputDecoration(
                      labelText: t('Service provider'),
                    ),
                    items: ['Bank', 'Government service center']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(t(value)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _serviceType = value;
                        _service = value == 'Bank'
                            ? _bankServices.first
                            : _governmentServices.first;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _service,
                    decoration: InputDecoration(labelText: t('Service')),
                    items: options
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(t(value)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _service = value ?? options.first),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _institutionController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: t('Bank or office name'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: t('Area or branch location'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _chooseDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text('${t('Slot date')}: $dateLabel'),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t('Choose time'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textCol,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _slots
                        .map(
                          (slot) => ChoiceChip(
                            label: Text(slot),
                            selected: slot == _selectedSlot,
                            onSelected: (_) =>
                                setState(() => _selectedSlot = slot),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _publishCounter,
                          decoration: InputDecoration(labelText: t('Counter')),
                          items:
                              List.generate(
                                    6,
                                    (index) => 'Counter ${index + 1}',
                                  )
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value,
                                      child: Text(t(value)),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) => setState(
                            () => _publishCounter = value ?? 'Counter 1',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _capacityController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(labelText: t('Places')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _publishSlot,
                    icon: const Icon(Icons.publish_rounded),
                    label: Text(t('Publish slot')),
                  ),
                  const SizedBox(height: 22),

                  // 4. MANAGE PUBLISHED SLOTS
                  Text(
                    t('Published slots'),
                    style: TextStyle(
                      fontSize: 18 * a11y.textScale,
                      fontWeight: FontWeight.bold,
                      color: textCol,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_availability.isEmpty)
                    Text(
                      t('No slots published yet.'),
                      style: const TextStyle(color: kMuted),
                    )
                  else
                    ..._availability.map(
                      (slot) => _buildPublishedSlotCard(
                        slot,
                        cardColor: cardColor,
                        textCol: textCol,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPendingRequestCard(
    Map<String, String> req, {
    required Color cardColor,
    required Color textCol,
  }) {
    final date = DateTime.tryParse(req['date'] ?? '');
    final dateLabel = date == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(date);
    final customerName = req['customerName'] ?? '';
    final customerNote = req['customerNote'] ?? '';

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
                const Icon(
                  Icons.pending_actions_rounded,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    customerName.isEmpty
                        ? (req['requestId'] ?? '')
                        : '$customerName · ${req['requestId'] ?? ''}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textCol,
                      fontSize: 15,
                    ),
                  ),
                ),
                Chip(label: Text(t('Pending'))),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${req['service']} · ${req['institution']} (${req['location']})',
            ),
            Text('$dateLabel · ${req['slot']} · ${req['counter']}'),
            if (customerNote.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${t('Note')}: $customerNote',
                  style: const TextStyle(color: kMuted, fontSize: 12.5),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    onPressed: () => _declineRequest(req),
                    icon: const Icon(Icons.close_rounded),
                    label: Text(t('Decline')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      try {
                        await AppointmentService.acceptBookingRequest(
                          req['requestId'] ?? '',
                        );
                        await _reloadAll();
                      } catch (error) {
                        _showActionError(error);
                      }
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: Text(t('Accept & token')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueueCard(
    Map<String, String> booking, {
    required Color cardColor,
    required Color textCol,
    required Color primary,
  }) {
    final status = booking['status'] ?? AppointmentService.statusBooked;
    final availabilityId = booking['availabilityId'];
    final counterBusy = _appointments.any(
      (other) =>
          other['availabilityId'] == availabilityId &&
          other['token'] != booking['token'] &&
          other['status'] == AppointmentService.statusCalled,
    );
    final arrivedInQueue =
        _appointments
            .where(
              (other) =>
                  other['availabilityId'] == availabilityId &&
                  other['status'] == AppointmentService.statusArrived,
            )
            .map((other) => other['token'] ?? '')
            .toList()
          ..sort();
    final isNextArrived =
        arrivedInQueue.isEmpty || arrivedInQueue.first == booking['token'];

    final next = switch (status) {
      AppointmentService.statusBooked => AppointmentService.statusArrived,
      AppointmentService.statusArrived => AppointmentService.statusCalled,
      AppointmentService.statusCalled => AppointmentService.statusCompleted,
      _ => null,
    };
    final action = switch (status) {
      AppointmentService.statusBooked => 'Mark customer arrived',
      AppointmentService.statusArrived => 'Call to counter',
      AppointmentService.statusCalled => 'Mark service completed',
      _ => '',
    };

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
                    booking['token'] ?? '',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textCol,
                    ),
                  ),
                ),
                Chip(label: Text(t(status))),
              ],
            ),
            if ((booking['customerName'] ?? '').isNotEmpty)
              Text(
                booking['customerName']!,
                style: TextStyle(fontWeight: FontWeight.w600, color: textCol),
              ),
            Text('${booking['service']} · ${booking['institution']}'),
            Text('${booking['slot']} · ${booking['counter']}'),
            if (next != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed:
                      status == AppointmentService.statusArrived &&
                          (counterBusy || !isNextArrived)
                      ? null
                      : () async {
                          try {
                            await AppointmentService.updateBookingStatus(
                              booking['requestId'] ?? booking['token'] ?? '',
                              next,
                            );
                            await _reloadAll();
                          } catch (error) {
                            _showActionError(error);
                          }
                        },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(
                    t(
                      status == AppointmentService.statusArrived && counterBusy
                          ? 'Counter is serving another token.'
                          : status == AppointmentService.statusArrived &&
                                !isNextArrived
                          ? 'Wait for earlier tokens.'
                          : action,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPublishedSlotCard(
    Map<String, String> slot, {
    required Color cardColor,
    required Color textCol,
  }) {
    final date = DateTime.tryParse(slot['date'] ?? '');
    final dateLabel = date == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(date);
    final remaining = AppointmentService.remainingSeats(slot, _appointments);
    final activeBookings = _appointments.any(
      (booking) =>
          booking['availabilityId'] == slot['id'] &&
          booking['status'] != AppointmentService.statusCompleted &&
          booking['status'] != AppointmentService.statusCancelled &&
          booking['status'] != AppointmentService.statusDeclined,
    );

    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          '${slot['institution']} · ${slot['service']}',
          style: TextStyle(fontWeight: FontWeight.bold, color: textCol),
        ),
        subtitle: Text(
          '${slot['location']} · $dateLabel · ${slot['slot']} · ${slot['counter']} · $remaining/${slot['capacity']} ${t('places left')}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: t('Update slot capacity'),
              onPressed: () => _editSlotCapacity(slot),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: t('Remove slot'),
              onPressed: activeBookings
                  ? null
                  : () async {
                      try {
                        await AppointmentService.removeAvailability(
                          slot['id'] ?? '',
                        );
                        await _reloadAll();
                      } catch (error) {
                        _showActionError(error);
                      }
                    },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
