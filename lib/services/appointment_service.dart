import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local prototype storage. These bookings are not sent to an institution.
class AppointmentService {
  static const _appointmentsKey = 'formsaathi_demo_appointments_v1';
  static const _portalProgressKey = 'formsaathi_portal_progress_v1';
  static const _tokenSequenceKey = 'formsaathi_demo_token_sequence_v1';
  static const _availabilityKey = 'formsaathi_demo_availability_v1';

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
    final sequence =
        (prefs.getInt('formsaathi_demo_slot_sequence_v1') ?? 0) + 1;
    await prefs.setInt('formsaathi_demo_slot_sequence_v1', sequence);
    final entry = <String, String>{
      'id': 'SLOT-${sequence.toString().padLeft(4, '0')}',
      'serviceType': serviceType,
      'service': service,
      'institution': institution,
      'location': location,
      'date': date.toIso8601String(),
      'slot': slot,
      'counter': counter,
      'capacity': capacity.toString(),
    };
    values.add(entry);
    await prefs.setString(_availabilityKey, jsonEncode(values));
    return entry;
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

  static Future<void> cancel(String token) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    appointments.removeWhere((entry) => entry['token'] == token);
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
  }

  static Future<Map<String, String>> bookPublishedSlot(
    Map<String, String> availability,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    final sequence = (prefs.getInt(_tokenSequenceKey) ?? 0) + 1;
    await prefs.setInt(_tokenSequenceKey, sequence);
    final date =
        DateTime.tryParse(availability['date'] ?? '') ?? DateTime.now();
    final token =
        'FS-${date.year.toString().padLeft(4, '0')}'
        '${date.month.toString().padLeft(2, '0')}'
        '${date.day.toString().padLeft(2, '0')}-${sequence.toString().padLeft(3, '0')}';
    final booking = <String, String>{
      'token': token,
      'availabilityId': availability['id'] ?? '',
      'serviceType': availability['serviceType'] ?? '',
      'service': availability['service'] ?? '',
      'institution': availability['institution'] ?? '',
      'location': availability['location'] ?? '',
      'date': date.toIso8601String(),
      'slot': availability['slot'] ?? '',
      'counter': availability['counter'] ?? '',
      'status': 'Booked',
    };
    appointments.add(booking);
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
    return booking;
  }

  static Future<void> updateBookingStatus(String token, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final appointments = await loadAppointments();
    for (final appointment in appointments) {
      if (appointment['token'] == token) appointment['status'] = status;
    }
    await prefs.setString(_appointmentsKey, jsonEncode(appointments));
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
