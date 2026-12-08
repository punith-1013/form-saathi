import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/form_catalogue_model.dart';

/// Local demo appointment & queue storage.
///
/// NOTE: No remote backend is configured in this project. All published slots
/// and bookings are stored locally on this device via SharedPreferences and do
/// not sync across separate devices.
class AppointmentService {
  static const _appointmentsKey = 'formsaathi_demo_appointments_v1';
  static const _portalProgressKey = 'formsaathi_portal_progress_v1';
  static const _tokenSequenceKey = 'formsaathi_demo_token_sequence_v1';
  static const _requestSequenceKey = 'formsaathi_demo_request_sequence_v1';
  static const _slotSequenceKey = 'formsaathi_demo_slot_sequence_v1';
  static const _availabilityKey = 'formsaathi_demo_availability_v1';

  static const String statusPending = 'Pending';
  static const String statusBooked = 'Booked';
  static const String statusArrived = 'Arrived';
  static const String statusCalled = 'Called to counter';
  static const String statusCompleted = 'Completed';
  static const String statusDeclined = 'Declined';
  static const String statusCancelled = 'Cancelled';

  static Future<List<Map<String, String>>> loadAvailability() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_availabilityKey);
      if (raw == null) return [];
      final value = jsonDecode(raw);
      if (value is! List) return [];
      return value
          .whereType<Map>()
          .map(
            (entry) => entry.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, String>> publishAvailability({
    required String serviceType,
    required String service,
    required String institution,
    required String location,
    required DateTime date,
    required String slot,
    required String counter,
    required int capacity,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final values = await loadAvailability();
    final sequence = (prefs.getInt(_slotSequenceKey) ?? 0) + 1;
    await prefs.setInt(_slotSequenceKey, sequence);
    final entry = <String, String>{
      'id': 'SLOT-${sequence.toString().padLeft(4, '0')}',
      'serviceType': serviceType,
      'service': service,
      'institution': institution,
      'location': location,
      'date': DateUtils.dateOnly(date).toIso8601String(),
      'slot': slot,
      'counter': counter,
      'capacity': capacity.toString(),
    };
    values.add(entry);
    await prefs.setString(_availabilityKey, jsonEncode(values));
    return entry;
  }

  static Future<void> updateAvailabilityCapacity(
    String id,
    int newCapacity,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final values = await loadAvailability();
    for (final entry in values) {
      if (entry['id'] == id) {
        entry['capacity'] = newCapacity.clamp(1, 200).toString();
      }
    }
    await prefs.setString(_availabilityKey, jsonEncode(values));
  }

  static Future<void> removeAvailability(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final values = await loadAvailability();
    values.removeWhere((entry) => entry['id'] == id);
    await prefs.setString(_availabilityKey, jsonEncode(values));
  }

  static Future<List<Map<String, String>>> loadAppointments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_appointmentsKey);
      if (raw == null) return [];
      final value = jsonDecode(raw);
      if (value is! List) return [];
      return value
          .whereType<Map>()
          .map(
            (entry) => entry.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Counts seats currently held by active (Pending/Booked/Arrived/Called/Completed)
  /// bookings for [slot]. Declined and Cancelled bookings release capacity.
  static int remainingSeats(
    Map<String, String> slot,
    List<Map<String, String>> appointments,
  ) {
    final capacity = int.tryParse(slot['capacity'] ?? '') ?? 0;
    final held = appointments
        .where(
          (a) =>
              a['availabilityId'] == slot['id'] &&
              a['status'] != statusCancelled &&
              a['status'] != statusDeclined,
        )
        .length;
    return (capacity - held).clamp(0, capacity).toInt();
  }

  /// Submits a customer booking request for a published slot.
  /// Starts in [statusPending]; a token is issued only after staff accepts.
  static Future<Map<String, String>> requestPublishedSlot(
    Map<String, String> availability, {
    required String customerName,
    String customerNote = '',
  }) async {
    final secretLeak =
        SensitiveSecretGuard.detectSecretLeak('$customerName $customerNote');
    if (secretLeak != null) {
      throw FormatException(secretLeak);
    }

    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    if (remainingSeats(availability, appointments) <= 0) {
      throw StateError('No remaining capacity in this slot.');
    }

    final sequence = (prefs.getInt(_requestSequenceKey) ?? 0) + 1;
    await prefs.setInt(_requestSequenceKey, sequence);
    final date =
        DateTime.tryParse(availability['date'] ?? '') ?? DateTime.now();
    final requestId = 'REQ-${sequence.toString().padLeft(4, '0')}';

    final booking = <String, String>{
      'requestId': requestId,
      'token': '',
      'availabilityId': availability['id'] ?? '',
      'serviceType': availability['serviceType'] ?? '',
      'service': availability['service'] ?? '',
      'institution': availability['institution'] ?? '',
      'location': availability['location'] ?? '',
      'date': date.toIso8601String(),
      'slot': availability['slot'] ?? '',
      'counter': availability['counter'] ?? '',
      'customerName': customerName.trim(),
      'customerNote': customerNote.trim(),
      'status': statusPending,
      'declineReason': '',
    };
    appointments.add(booking);
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
    return booking;
  }

  /// Backward-compatible helper that immediately books & issues a token.
  static Future<Map<String, String>> bookPublishedSlot(
    Map<String, String> availability,
  ) async {
    final req = await requestPublishedSlot(
      availability,
      customerName: 'Guest',
    );
    return acceptBookingRequest(req['requestId']!);
  }

  /// Staff accepts a pending request and issues a sequential token.
  static Future<Map<String, String>> acceptBookingRequest(
    String requestId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    final sequence = (prefs.getInt(_tokenSequenceKey) ?? 0) + 1;
    await prefs.setInt(_tokenSequenceKey, sequence);

    Map<String, String>? updated;
    for (final appointment in appointments) {
      if (appointment['requestId'] == requestId) {
        final date =
            DateTime.tryParse(appointment['date'] ?? '') ?? DateTime.now();
        final token =
            'FS-${date.year.toString().padLeft(4, '0')}'
            '${date.month.toString().padLeft(2, '0')}'
            '${date.day.toString().padLeft(2, '0')}-${sequence.toString().padLeft(3, '0')}';
        appointment['token'] = token;
        appointment['status'] = statusBooked;
        appointment['declineReason'] = '';
        updated = appointment;
        break;
      }
    }
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
    if (updated == null) {
      throw StateError('Booking request not found.');
    }
    return updated;
  }

  /// Staff declines a pending request with an explanation.
  static Future<void> declineBookingRequest(
    String requestId, {
    String reason =
        'This slot is unavailable. Please choose another available slot.',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    for (final appointment in appointments) {
      if (appointment['requestId'] == requestId) {
        appointment['status'] = statusDeclined;
        appointment['token'] = '';
        appointment['declineReason'] = reason.trim().isEmpty
            ? 'This slot is unavailable. Please choose another available slot.'
            : reason.trim();
        break;
      }
    }
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
  }

  /// Customer reschedules an existing Pending or Booked appointment to a new
  /// published slot with available capacity. Resets status to Pending.
  static Future<Map<String, String>> rescheduleBooking(
    String requestIdOrToken,
    Map<String, String> newAvailability,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    if (remainingSeats(newAvailability, appointments) <= 0) {
      throw StateError('No remaining capacity in the selected slot.');
    }

    final date =
        DateTime.tryParse(newAvailability['date'] ?? '') ?? DateTime.now();
    Map<String, String>? updated;
    for (final appointment in appointments) {
      if (appointment['requestId'] == requestIdOrToken ||
          (appointment['token'] ?? '').isNotEmpty &&
              appointment['token'] == requestIdOrToken) {
        final status = appointment['status'] ?? '';
        if (status != statusPending &&
            status != statusBooked &&
            status != statusDeclined) {
          throw StateError(
            'Only Pending, Booked, or Declined appointments can be rescheduled.',
          );
        }
        appointment['availabilityId'] = newAvailability['id'] ?? '';
        appointment['serviceType'] = newAvailability['serviceType'] ?? '';
        appointment['service'] = newAvailability['service'] ?? '';
        appointment['institution'] = newAvailability['institution'] ?? '';
        appointment['location'] = newAvailability['location'] ?? '';
        appointment['date'] = date.toIso8601String();
        appointment['slot'] = newAvailability['slot'] ?? '';
        appointment['counter'] = newAvailability['counter'] ?? '';
        appointment['status'] = statusPending;
        appointment['token'] = '';
        appointment['declineReason'] = '';
        updated = appointment;
        break;
      }
    }
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
    if (updated == null) {
      throw StateError('Appointment not found.');
    }
    return updated;
  }

  /// Cancels an appointment by requestId or token and frees its capacity.
  static Future<void> cancel(String requestIdOrToken) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    for (final appointment in appointments) {
      if (appointment['requestId'] == requestIdOrToken ||
          ((appointment['token'] ?? '').isNotEmpty &&
              appointment['token'] == requestIdOrToken)) {
        appointment['status'] = statusCancelled;
      }
    }
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
  }

  static Future<void> removeAppointment(String requestIdOrToken) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    appointments.removeWhere(
      (entry) =>
          entry['requestId'] == requestIdOrToken ||
          ((entry['token'] ?? '').isNotEmpty &&
              entry['token'] == requestIdOrToken),
    );
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
  }

  static Future<void> updateBookingStatus(
    String requestIdOrToken,
    String status,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    for (final appointment in appointments) {
      if (appointment['requestId'] == requestIdOrToken ||
          ((appointment['token'] ?? '').isNotEmpty &&
              appointment['token'] == requestIdOrToken)) {
        appointment['status'] = status;
      }
    }
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
  }

  /// Deterministic booking assistant: recommends the best matching published
  /// slot that still has capacity. Never invents availability.
  static Map<String, String>? recommendBestSlot({
    required List<Map<String, String>> availability,
    required List<Map<String, String>> appointments,
    required String serviceType,
    String? institution,
    String? service,
    DateTime? preferredDate,
    String timePreference = 'Any', // 'Any', 'Morning', 'Afternoon'
  }) {
    final candidates = availability.where((slot) {
      if (slot['serviceType'] != serviceType) return false;
      if (institution != null &&
          institution.isNotEmpty &&
          slot['institution'] != institution) {
        return false;
      }
      if (service != null && service.isNotEmpty && slot['service'] != service) {
        return false;
      }
      if (remainingSeats(slot, appointments) <= 0) return false;

      if (timePreference == 'Morning') {
        final s = slot['slot'] ?? '';
        if (!s.startsWith('09:') && !s.startsWith('10:') && !s.startsWith('11:')) {
          return false;
        }
      } else if (timePreference == 'Afternoon') {
        final s = slot['slot'] ?? '';
        if (!s.startsWith('12:') && !s.startsWith('14:') && !s.startsWith('15:')) {
          return false;
        }
      }
      return true;
    }).toList();

    if (candidates.isEmpty) return null;

    candidates.sort((a, b) {
      final dateA = DateTime.tryParse(a['date'] ?? '') ?? DateTime(2099);
      final dateB = DateTime.tryParse(b['date'] ?? '') ?? DateTime(2099);

      if (preferredDate != null) {
        final prefDay = DateUtils.dateOnly(preferredDate);
        final diffA = DateUtils.dateOnly(dateA).difference(prefDay).inDays.abs();
        final diffB = DateUtils.dateOnly(dateB).difference(prefDay).inDays.abs();
        if (diffA != diffB) return diffA.compareTo(diffB);
      }

      final dateCmp = dateA.compareTo(dateB);
      if (dateCmp != 0) return dateCmp;

      final timeCmp = (a['slot'] ?? '').compareTo(b['slot'] ?? '');
      if (timeCmp != 0) return timeCmp;

      // Prefer slots with more remaining capacity
      return remainingSeats(b, appointments)
          .compareTo(remainingSeats(a, appointments));
    });

    return candidates.first;
  }

  static Future<bool> portalStepDone(String serviceId) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getStringList(_portalProgressKey) ?? const <String>[];
    return value.contains(serviceId);
  }

  static Future<void> setPortalStepDone(String serviceId, bool done) async {
    final prefs = await SharedPreferences.getInstance();
    final value = (prefs.getStringList(_portalProgressKey) ?? <String>[])
        .toSet();
    if (done) {
      value.add(serviceId);
    } else {
      value.remove(serviceId);
    }
    await prefs.setStringList(_portalProgressKey, value.toList());
  }
}
