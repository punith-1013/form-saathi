import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show OtpType;

import '../models/form_catalogue_model.dart';
import 'backend_config.dart';

/// Shared appointment operations. Slots and bookings live in Supabase, not on
/// one device. Local preferences are used only for a user's portal checklist.
class AppointmentService {
  static const _portalProgressKey = 'formsaathi_portal_progress_v1';

  static const String statusPending = 'Pending';
  static const String statusBooked = 'Booked';
  static const String statusArrived = 'Arrived';
  static const String statusCalled = 'Called to counter';
  static const String statusCompleted = 'Completed';
  static const String statusDeclined = 'Declined';
  static const String statusCancelled = 'Cancelled';

  static Future<void> ensureCustomerSession() async {
    if (!BackendConfig.isConfigured) throw StateError(_setupMessage);
    if (BackendConfig.client.auth.currentSession == null) {
      await BackendConfig.client.auth.signInAnonymously();
    }
  }

  static const _setupMessage =
      'Shared appointments are not configured. Connect the institution backend before using slots.';

  static Future<Map<String, dynamic>> signInStaff({
    required String email,
    required String password,
  }) async {
    if (!BackendConfig.isConfigured) throw StateError(_setupMessage);
    final auth = BackendConfig.client.auth;
    final response = await auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) throw StateError('Staff sign-in failed.');
    final membership = await BackendConfig.client
        .from('staff_memberships')
        .select('full_name, institution_name, default_location, role')
        .eq('user_id', user.id)
        .eq('active', true)
        .maybeSingle();
    if (membership == null) {
      await auth.signOut();
      throw StateError(
        'This staff account has not been activated by an institution administrator.',
      );
    }
    return Map<String, dynamic>.from(membership);
  }

  static Future<void> registerStaff({
    required String fullName,
    required String institution,
    required String location,
    required String email,
  }) async {
    if (!BackendConfig.isConfigured) throw StateError(_setupMessage);
    await BackendConfig.client.auth.signInWithOtp(
      email: email.trim(),
      shouldCreateUser: true,
      data: {
        'formsaathi_staff_signup': true,
        'full_name': fullName.trim(),
        'institution_name': institution.trim(),
        'default_location': location.trim(),
      },
    );
  }

  static Future<Map<String, dynamic>> verifyStaffSignupOtp({
    required String email,
    required String token,
  }) async {
    final response = await BackendConfig.client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.email,
    );
    final user = response.user;
    if (user == null) throw StateError('Staff email verification failed.');
    return _activeStaffMembership(user.id);
  }

  static Future<void> sendStaffLoginOtp(String email) async {
    if (!BackendConfig.isConfigured) throw StateError(_setupMessage);
    await BackendConfig.client.auth.signInWithOtp(
      email: email.trim(),
      shouldCreateUser: false,
    );
  }

  static Future<Map<String, dynamic>> verifyStaffLoginOtp({
    required String email,
    required String token,
  }) async {
    final response = await BackendConfig.client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.email,
    );
    final user = response.user;
    if (user == null) throw StateError('Staff sign-in failed.');
    return _activeStaffMembership(user.id);
  }

  static Future<Map<String, dynamic>> _activeStaffMembership(
    String userId,
  ) async {
    final membership = await BackendConfig.client
        .from('staff_memberships')
        .select('full_name, institution_name, default_location, role')
        .eq('user_id', userId)
        .eq('active', true)
        .maybeSingle();
    if (membership == null) {
      await BackendConfig.client.auth.signOut();
      throw StateError(
        'Staff access was not created. Check that the auto-activation migration has been run.',
      );
    }
    return Map<String, dynamic>.from(membership);
  }

  static Future<void> signOutStaff() async {
    if (BackendConfig.isConfigured) await BackendConfig.client.auth.signOut();
  }

  static Future<Map<String, dynamic>?> currentStaffMembership() async {
    if (!BackendConfig.isConfigured) throw StateError(_setupMessage);
    final user = BackendConfig.client.auth.currentUser;
    if (user == null) throw StateError('Please sign in as staff again.');
    final row = await BackendConfig.client
        .from('staff_memberships')
        .select('full_name, institution_name, default_location, role')
        .eq('user_id', user.id)
        .eq('active', true)
        .maybeSingle();
    if (row == null) throw StateError('Staff access has been disabled.');
    return Map<String, dynamic>.from(row);
  }

  static Map<String, String> _slotFromRow(Map row) => {
    'id': '${row['id'] ?? ''}',
    'serviceType': '${row['service_type'] ?? ''}',
    'service': '${row['service'] ?? ''}',
    'institution': '${row['institution_name'] ?? ''}',
    'location': '${row['location'] ?? ''}',
    'date': '${row['visit_date'] ?? ''}',
    'slot': '${row['time_slot'] ?? ''}',
    'counter': '${row['counter'] ?? ''}',
    'capacity': '${row['capacity'] ?? '0'}',
    'remaining': '${row['remaining'] ?? ''}',
  };

  static Map<String, String> _appointmentFromRow(Map row) {
    final date = DateTime.tryParse('${row['visit_date'] ?? ''}');
    final tokenNo = row['token_no'];
    final token = tokenNo == null || date == null
        ? ''
        : 'FS-${date.year.toString().padLeft(4, '0')}'
              '${date.month.toString().padLeft(2, '0')}'
              '${date.day.toString().padLeft(2, '0')}-${tokenNo.toString().padLeft(3, '0')}';
    return {
      'requestId': '${row['id'] ?? ''}',
      'token': token,
      'tokenNo': '${tokenNo ?? ''}',
      'availabilityId': '${row['slot_id'] ?? ''}',
      'serviceType': '${row['service_type'] ?? ''}',
      'service': '${row['service'] ?? ''}',
      'institution': '${row['institution_name'] ?? ''}',
      'location': '${row['location'] ?? ''}',
      'date': '${row['visit_date'] ?? ''}',
      'slot': '${row['time_slot'] ?? ''}',
      'counter': '${row['counter'] ?? ''}',
      'customerName': '${row['customer_name'] ?? ''}',
      'customerNote': '${row['customer_note'] ?? ''}',
      'status': '${row['status'] ?? statusPending}',
      'declineReason': '${row['decline_reason'] ?? ''}',
    };
  }

  static Future<List<Map<String, String>>> loadAvailability() async {
    await ensureCustomerSession();
    final client = BackendConfig.client;
    final rows = await client
        .from('appointment_slots')
        .select()
        .eq('status', 'published')
        .gte(
          'visit_date',
          DateUtils.dateOnly(DateTime.now()).toIso8601String().substring(0, 10),
        )
        .order('visit_date')
        .order('time_slot');
    final counts = await client.rpc('open_slot_counts');
    final remainingById = <String, int>{};
    for (final row in (counts as List)) {
      remainingById['${row['slot_id']}'] = (row['remaining'] as num).toInt();
    }
    return rows.map((row) {
      final slot = _slotFromRow(row);
      slot['remaining'] = '${remainingById[slot['id']] ?? 0}';
      return slot;
    }).toList();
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
    final user = BackendConfig.client.auth.currentUser;
    if (user == null) throw StateError('Please sign in as staff again.');
    final row = await BackendConfig.client
        .from('appointment_slots')
        .insert({
          'institution_name': institution.trim(),
          'service_type': serviceType,
          'service': service,
          'location': location.trim(),
          'visit_date': DateUtils.dateOnly(date)
              .toIso8601String()
              .substring(0, 10),
          'time_slot': slot,
          'counter': counter,
          'capacity': capacity,
          'created_by': user.id,
        })
        .select()
        .single();
    return _slotFromRow(row);
  }

  static Future<void> updateAvailabilityCapacity(
    String id,
    int newCapacity,
  ) async {
    await BackendConfig.client.rpc(
      'staff_update_slot_capacity',
      params: {'p_slot_id': id, 'p_capacity': newCapacity.clamp(1, 200)},
    );
  }

  static Future<void> removeAvailability(String id) async {
    await BackendConfig.client.rpc(
      'staff_cancel_slot',
      params: {'p_slot_id': id},
    );
  }

  static Future<List<Map<String, String>>> loadAppointments() async {
    await ensureCustomerSession();
    final rows = await BackendConfig.client
        .from('appointment_requests')
        .select()
        .order('visit_date')
        .order('time_slot')
        .order('created_at');
    return rows.map(_appointmentFromRow).toList();
  }

  static int remainingSeats(
    Map<String, String> slot,
    List<Map<String, String>> appointments,
  ) {
    final authoritative = int.tryParse(slot['remaining'] ?? '');
    if (authoritative != null) return authoritative.clamp(0, 200).toInt();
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

  static Future<Map<String, String>> requestPublishedSlot(
    Map<String, String> availability, {
    required String customerName,
    String customerNote = '',
  }) async {
    final secretLeak = SensitiveSecretGuard.detectSecretLeak(
      '$customerName $customerNote',
    );
    if (secretLeak != null) throw FormatException(secretLeak);
    await ensureCustomerSession();
    final row = await BackendConfig.client.rpc(
      'request_appointment',
      params: {
        'p_slot_id': availability['id'],
        'p_customer_name': customerName.trim(),
        'p_customer_note': customerNote.trim(),
      },
    );
    return _appointmentFromRow(Map<String, dynamic>.from(row as Map));
  }

  static Future<Map<String, String>> bookPublishedSlot(
    Map<String, String> availability,
  ) async {
    final request = await requestPublishedSlot(
      availability,
      customerName: 'Guest',
    );
    return acceptBookingRequest(request['requestId']!);
  }

  static Future<Map<String, String>> acceptBookingRequest(
    String requestId,
  ) async {
    final row = await BackendConfig.client.rpc(
      'staff_accept_appointment',
      params: {'p_appointment_id': requestId},
    );
    return _appointmentFromRow(Map<String, dynamic>.from(row as Map));
  }

  static Future<void> declineBookingRequest(
    String requestId, {
    String reason =
        'This slot is unavailable. Please choose another available slot.',
  }) async {
    await BackendConfig.client.rpc(
      'staff_decline_appointment',
      params: {'p_appointment_id': requestId, 'p_reason': reason},
    );
  }

  static Future<Map<String, String>> rescheduleBooking(
    String requestIdOrToken,
    Map<String, String> newAvailability,
  ) async {
    final appointments = await loadAppointments();
    final old = appointments.firstWhere(
      (a) =>
          a['requestId'] == requestIdOrToken || a['token'] == requestIdOrToken,
    );
    final row = await BackendConfig.client.rpc(
      'customer_reschedule_appointment',
      params: {
        'p_appointment_id': old['requestId'],
        'p_new_slot_id': newAvailability['id'],
        'p_customer_name': old['customerName'],
        'p_customer_note': old['customerNote'] ?? '',
      },
    );
    return _appointmentFromRow(Map<String, dynamic>.from(row as Map));
  }

  static Future<void> cancel(String requestIdOrToken) async {
    final id = await _requestId(requestIdOrToken);
    await BackendConfig.client.rpc(
      'customer_cancel_appointment',
      params: {'p_appointment_id': id},
    );
  }

  static Future<void> removeAppointment(String requestIdOrToken) async =>
      cancel(requestIdOrToken);

  static Future<void> updateBookingStatus(
    String requestIdOrToken,
    String status,
  ) async {
    final id = await _requestId(requestIdOrToken);
    await BackendConfig.client.rpc(
      'staff_update_appointment_status',
      params: {'p_appointment_id': id, 'p_status': status},
    );
  }

  static Future<String> _requestId(String idOrToken) async {
    if (idOrToken.startsWith('FS-')) {
      final appointments = await loadAppointments();
      return appointments.firstWhere(
        (a) => a['token'] == idOrToken,
      )['requestId']!;
    }
    return idOrToken;
  }

  static Map<String, String>? recommendBestSlot({
    required List<Map<String, String>> availability,
    required List<Map<String, String>> appointments,
    required String serviceType,
    String? institution,
    String? service,
    DateTime? preferredDate,
    String timePreference = 'Any',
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
      if (remainingSeats(slot, appointments) <= 0) {
        return false;
      }
      final time = slot['slot'] ?? '';
      if (timePreference == 'Morning' &&
          !time.startsWith(RegExp(r'09:|10:|11:'))) {
        return false;
      }
      if (timePreference == 'Afternoon' &&
          !time.startsWith(RegExp(r'12:|14:|15:'))) {
        return false;
      }
      return true;
    }).toList();
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) {
      final da = DateTime.tryParse(a['date'] ?? '') ?? DateTime(2099);
      final db = DateTime.tryParse(b['date'] ?? '') ?? DateTime(2099);
      if (preferredDate != null) {
        final delta = DateUtils.dateOnly(da)
            .difference(DateUtils.dateOnly(preferredDate))
            .inDays
            .abs()
            .compareTo(
              DateUtils.dateOnly(db)
                  .difference(DateUtils.dateOnly(preferredDate))
                  .inDays
                  .abs(),
            );
        if (delta != 0) return delta;
      }
      final dateCmp = da.compareTo(db);
      if (dateCmp != 0) return dateCmp;
      return (a['slot'] ?? '').compareTo(b['slot'] ?? '');
    });
    return candidates.first;
  }

  static Future<bool> portalStepDone(String serviceId) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_portalProgressKey) ?? const <String>[])
        .contains(serviceId);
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
