import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../models/form_catalogue_model.dart';
import '../services/appointment_service.dart';
import '../services/external_link_service.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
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
  final _searchController = TextEditingController();
  int _section = 0;
  bool _staffLoggedIn = false;
  String _serviceType = 'Bank';
  String _service = _bankServices.first;
  String _selectedSlot = _slots.first;
  String _publishCounter = 'Counter 1';
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String _verificationServiceId = 'karnataka_seva_sindhu_income_caste';
  List<Map<String, String>> _appointments = [];
  List<Map<String, String>> _availability = [];
  final Set<String> _checkedDocuments = {};
  bool _portalDone = false;
  bool _saving = false;

  FormCatalogueItem get _verificationForm => formCatalogueList.firstWhere(
    (form) => form.id == _verificationServiceId,
    orElse: () => formCatalogueList.first,
  );

  @override
  void initState() {
    super.initState();
    _loadAppointments();
    _loadAvailability();
    _loadPortalProgress();
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    final values = await AppointmentService.loadAppointments();
    if (mounted) setState(() => _appointments = values);
  }

  Future<void> _loadAvailability() async {
    final values = await AppointmentService.loadAvailability();
    if (mounted) setState(() => _availability = values);
  }

  Future<void> _selectSection(int section) async {
    if (section == 2 && !_staffLoggedIn) {
      final allowed = await _showStaffDemoLogin();
      if (!mounted) return;
      if (!allowed) return;
      _staffLoggedIn = true;
      await _loadAppointments();
      await _loadAvailability();
    }
    if (section != 2 && _section == 2) _staffLoggedIn = false;
    if (mounted) setState(() => _section = section);
  }

  Future<bool> _showStaffDemoLogin() async {
    final idController = TextEditingController();
    final pinController = TextEditingController();
    final allowed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('Staff demo access')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t('Demo access only. This is not an employee account.')),
            const SizedBox(height: 10),
            TextField(
              controller: idController,
              decoration: InputDecoration(labelText: t('Demo staff ID')),
            ),
            TextField(
              controller: pinController,
              obscureText: true,
              decoration: InputDecoration(labelText: t('Demo access code')),
            ),
            const SizedBox(height: 8),
            Text(
              '${t('Demo ID')}: staff-demo  ·  ${t('Code')}: 1234',
              style: const TextStyle(color: kMuted, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              idController.text.trim() == 'staff-demo' &&
                  pinController.text == '1234',
            ),
            child: Text(t('Enter demo staff mode')),
          ),
        ],
      ),
    );
    idController.dispose();
    pinController.dispose();
    if (allowed == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('Demo login did not match. Try the sample ID and code.'),
          ),
        ),
      );
    }
    return allowed == true;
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
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _bookSlot(Map<String, String> availableSlot) async {
    setState(() => _saving = true);
    try {
      final booking = await AppointmentService.bookPublishedSlot(availableSlot);
      await _loadAppointments();
      await _loadAvailability();
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(t('Visit plan saved')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${t('Preparation token')}: ${booking['token']}'),
              const SizedBox(height: 10),
              Text(
                t(
                  'This is a FormSaathi demo token only. It does not reserve a real slot or give queue priority.',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(t('Close')),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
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

  List<FormCatalogueItem> get _publicForms =>
      formCatalogueList.where((form) => form.isPublicService).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaper,
      appBar: AppBar(
        title: Text(t('Visit planning & online steps')),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              t('Plan your visit or prepare for an official online service.'),
              style: const TextStyle(color: kMuted),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<int>(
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
                  ButtonSegment(
                    value: 2,
                    label: Text(t('Staff demo')),
                    icon: const Icon(Icons.support_agent_rounded),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (value) => _selectSection(value.first),
              ),
            ),
            const SizedBox(height: 16),
            if (_section == 0) _buildBookingSection(),
            if (_section == 1) _buildOnlineSection(),
            if (_section == 2) _buildStaffSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingSection() {
    final options = _serviceType == 'Bank'
        ? _bankServices
        : _governmentServices;
    final visitSlots = _availability.where((entry) {
      final slotDate = DateTime.tryParse(entry['date'] ?? '');
      final query = _searchController.text.trim().toLowerCase();
      final matchesLocation =
          query.isEmpty ||
          '${entry['institution']} ${entry['location']}'.toLowerCase().contains(
            query,
          );
      return entry['serviceType'] == _serviceType &&
          entry['service'] == _service &&
          slotDate != null &&
          DateUtils.isSameDay(slotDate, _date) &&
          matchesLocation &&
          _remainingSeats(entry) > 0;
    }).toList();
    final dayLabel = MaterialLocalizations.of(context).formatMediumDate(_date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _notice(
          Icons.people_alt_outlined,
          'Demo booking board',
          'Slots published in Staff demo mode appear here on this device. A real booking needs the institution’s approved appointment system.',
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _serviceType,
          decoration: InputDecoration(
            labelText: t('Service provider'),
            border: const OutlineInputBorder(),
          ),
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
              _service = value == 'Bank'
                  ? _bankServices.first
                  : _governmentServices.first;
            });
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _service,
          decoration: InputDecoration(
            labelText: t('What do you need to do?'),
            border: const OutlineInputBorder(),
          ),
          items: options
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: Text(t(value))),
              )
              .toList(),
          onChanged: (value) =>
              setState(() => _service = value ?? options.first),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _chooseDate,
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text('${t('Choose visit date')}: $dayLabel'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            labelText: t('Search institution or area'),
            prefixIcon: const Icon(Icons.search_rounded),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 18),
        Text(
          t('Slots published by demo staff'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (visitSlots.isEmpty)
          Text(
            t(
              'No open slots for this service and date. Staff can publish a demo slot.',
            ),
            style: const TextStyle(color: kMuted),
          )
        else
          ...visitSlots.map(_customerSlotCard),
        const SizedBox(height: 18),
        Text(
          t('Saved visit plans'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_appointments.isEmpty)
          Text(
            t('Your saved visit plans will appear here.'),
            style: const TextStyle(color: kMuted),
          )
        else
          ..._appointments.reversed.map(_appointmentCard),
      ],
    );
  }

  int _remainingSeats(Map<String, String> slot) {
    final capacity = int.tryParse(slot['capacity'] ?? '') ?? 0;
    final booked = _appointments
        .where(
          (appointment) =>
              appointment['availabilityId'] == slot['id'] &&
              appointment['status'] != 'Cancelled',
        )
        .length;
    return (capacity - booked).clamp(0, capacity).toInt();
  }

  Widget _customerSlotCard(Map<String, String> slot) {
    final slotDate = DateTime.tryParse(slot['date'] ?? '');
    final dateLabel = slotDate == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(slotDate);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              slot['institution'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text('${slot['location']} · $dateLabel'),
            Text('${slot['slot']} · ${t(slot['counter'] ?? 'Counter 1')}'),
            Text('${_remainingSeats(slot)} ${t('places left')}'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving || _remainingSeats(slot) == 0
                    ? null
                    : () => _bookSlot(slot),
                icon: const Icon(Icons.confirmation_num_outlined),
                label: Text(t('Book this demo slot')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appointmentCard(Map<String, String> appointment) {
    final parsedDate = DateTime.tryParse(appointment['date'] ?? '');
    final dateText = parsedDate == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(parsedDate);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.confirmation_number_outlined, color: kTeal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    appointment['token'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: t('Remove plan'),
                  onPressed: () async {
                    await AppointmentService.cancel(appointment['token'] ?? '');
                    await _loadAppointments();
                  },
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Text('${appointment['service']} · ${appointment['institution']}'),
            Text(
              '${appointment['location']} · $dateText · ${appointment['slot']} · ${appointment['counter']}',
            ),
            Text(
              '${t('Status')}: ${t(appointment['status'] ?? 'Booked')}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              t('Demo token only — not an official queue token.'),
              style: const TextStyle(color: kMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffSection() {
    final options = _serviceType == 'Bank'
        ? _bankServices
        : _governmentServices;
    final queue = List<Map<String, String>>.of(_appointments)
      ..sort((a, b) => (a['token'] ?? '').compareTo(b['token'] ?? ''));
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(_date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _notice(
          Icons.admin_panel_settings_outlined,
          'Staff demo desk',
          'Publish slots for the customer view, then follow each demo token from booking to counter service. This staff board is stored on this device only.',
        ),
        const SizedBox(height: 12),
        Text(
          t('Publish a visit slot'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _serviceType,
          decoration: InputDecoration(
            labelText: t('Service provider'),
            border: const OutlineInputBorder(),
          ),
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
              _service = value == 'Bank'
                  ? _bankServices.first
                  : _governmentServices.first;
            });
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _service,
          decoration: InputDecoration(
            labelText: t('Service'),
            border: const OutlineInputBorder(),
          ),
          items: options
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: Text(t(value))),
              )
              .toList(),
          onChanged: (value) =>
              setState(() => _service = value ?? options.first),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _institutionController,
          decoration: InputDecoration(
            labelText: t('Bank or office name'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _locationController,
          decoration: InputDecoration(
            labelText: t('Area or branch location'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _chooseDate,
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text('${t('Slot date')}: $dateLabel'),
        ),
        const SizedBox(height: 8),
        Text(
          t('Choose time'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _slots
              .map(
                (slot) => ChoiceChip(
                  label: Text(slot),
                  selected: slot == _selectedSlot,
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _publishCounter,
                decoration: InputDecoration(
                  labelText: t('Counter'),
                  border: const OutlineInputBorder(),
                ),
                items: List.generate(6, (index) => 'Counter ${index + 1}')
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(t(value))),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _publishCounter = value ?? 'Counter 1'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: t('Places'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: _publishSlot,
          icon: const Icon(Icons.publish_rounded),
          label: Text(t('Publish demo slot')),
        ),
        const SizedBox(height: 18),
        Text(
          t('Published slots'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        if (_availability.isEmpty)
          Text(
            t('No demo slots published yet.'),
            style: const TextStyle(color: kMuted),
          )
        else
          ..._availability.map(_staffSlotCard),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                t('Token queue'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '${_appointments.where((a) => a['status'] != 'Completed').length} ${t('open')}',
              style: const TextStyle(color: kTeal, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (_appointments.isEmpty)
          Text(
            t('Customer bookings will appear here.'),
            style: const TextStyle(color: kMuted),
          )
        else
          ...queue.map(_staffBookingCard),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            _staffLoggedIn = false;
            _section = 0;
          }),
          icon: const Icon(Icons.logout_rounded),
          label: Text(t('Exit staff demo mode')),
        ),
      ],
    );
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
        SnackBar(content: Text(t('This demo slot is already published.'))),
      );
      return;
    }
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
    await _loadAvailability();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t('Demo slot published for customer view.'))),
    );
  }

  Widget _staffSlotCard(Map<String, String> slot) {
    final date = DateTime.tryParse(slot['date'] ?? '');
    final dateLabel = date == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(date);
    final activeBookings = _appointments.any(
      (booking) =>
          booking['availabilityId'] == slot['id'] &&
          booking['status'] != 'Completed',
    );
    return Card(
      child: ListTile(
        title: Text(
          '${slot['institution']} · ${slot['service']}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${slot['location']} · $dateLabel · ${slot['slot']} · ${slot['counter']} · ${_remainingSeats(slot)}/${slot['capacity']} ${t('places left')}',
        ),
        trailing: IconButton(
          tooltip: t('Remove slot'),
          onPressed: activeBookings
              ? null
              : () async {
                  await AppointmentService.removeAvailability(slot['id'] ?? '');
                  await _loadAvailability();
                },
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ),
    );
  }

  Widget _staffBookingCard(Map<String, String> booking) {
    final status = booking['status'] ?? 'Booked';
    final availabilityId = booking['availabilityId'];
    final counterBusy = _appointments.any(
      (other) =>
          other['availabilityId'] == availabilityId &&
          other['token'] != booking['token'] &&
          other['status'] == 'Called to counter',
    );
    final arrivedInQueue =
        _appointments
            .where(
              (other) =>
                  other['availabilityId'] == availabilityId &&
                  other['status'] == 'Arrived',
            )
            .map((other) => other['token'] ?? '')
            .toList()
          ..sort();
    final isNextArrived =
        arrivedInQueue.isEmpty || arrivedInQueue.first == booking['token'];
    final next = switch (status) {
      'Booked' => 'Arrived',
      'Arrived' => 'Called to counter',
      'Called to counter' => 'Completed',
      _ => null,
    };
    final action = switch (status) {
      'Booked' => 'Mark customer arrived',
      'Arrived' => 'Call to counter',
      'Called to counter' => 'Mark service completed',
      _ => '',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.confirmation_number_outlined, color: kTeal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking['token'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(label: Text(t(status))),
              ],
            ),
            Text('${booking['service']} · ${booking['institution']}'),
            Text('${booking['slot']} · ${booking['counter']}'),
            if (next != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed:
                      status == 'Arrived' && (counterBusy || !isNextArrived)
                      ? null
                      : () async {
                          await AppointmentService.updateBookingStatus(
                            booking['token'] ?? '',
                            next,
                          );
                          await _loadAppointments();
                          await _loadAvailability();
                        },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(
                    t(
                      status == 'Arrived' && counterBusy
                          ? 'Counter is serving another token.'
                          : status == 'Arrived' && !isNextArrived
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

  Widget _buildOnlineSection() {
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
            border: const OutlineInputBorder(),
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
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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
        ),
        _portalCard(
          title: 'UIDAI appointment booking',
          subtitle: 'Aadhaar appointment and update services',
          url: 'https://bookappointment.uidai.gov.in/',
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
  }) {
    return Card(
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
