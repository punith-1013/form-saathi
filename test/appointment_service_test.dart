import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:form_saathi/services/appointment_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Appointment lifecycle: publish, pending request, accept token, status updates',
      () async {
    final slotDate = DateTime(2026, 12, 10);
    final slot = await AppointmentService.publishAvailability(
      serviceType: 'Bank',
      service: 'Account opening',
      institution: 'State Bank of India',
      location: 'Indiranagar',
      date: slotDate,
      slot: '10:00–11:00',
      counter: 'Counter 1',
      capacity: 2,
    );

    var availability = await AppointmentService.loadAvailability();
    var appointments = await AppointmentService.loadAppointments();
    expect(availability.length, 1);
    expect(AppointmentService.remainingSeats(slot, appointments), 2);

    // Customer submits request -> Pending, no token yet, capacity decreases
    final req = await AppointmentService.requestPublishedSlot(
      slot,
      customerName: 'Asha Kumar',
      customerNote: 'Opening new savings account',
    );
    expect(req['status'], AppointmentService.statusPending);
    expect(req['token'], '');

    appointments = await AppointmentService.loadAppointments();
    expect(AppointmentService.remainingSeats(slot, appointments), 1);

    // Staff accepts -> Booked + Token issued
    final accepted = await AppointmentService.acceptBookingRequest(
      req['requestId']!,
    );
    expect(accepted['status'], AppointmentService.statusBooked);
    expect(accepted['token'], startsWith('FS-20261210-'));

    // Staff advances visit status
    await AppointmentService.updateBookingStatus(
      accepted['requestId']!,
      AppointmentService.statusArrived,
    );
    await AppointmentService.updateBookingStatus(
      accepted['requestId']!,
      AppointmentService.statusCalled,
    );
    await AppointmentService.updateBookingStatus(
      accepted['requestId']!,
      AppointmentService.statusCompleted,
    );

    appointments = await AppointmentService.loadAppointments();
    expect(appointments.first['status'], AppointmentService.statusCompleted);
  });

  test('Declining or cancelling releases slot capacity and blocks secrets',
      () async {
    final slot = await AppointmentService.publishAvailability(
      serviceType: 'Government service center',
      service: 'Certificate or government form',
      institution: 'Karnataka One',
      location: 'Malleshwaram',
      date: DateTime(2026, 12, 11),
      slot: '11:00–12:00',
      counter: 'Counter 2',
      capacity: 1,
    );

    // Secret guardrail blocks OTP/PIN/CVV/password
    await expectLater(
      () => AppointmentService.requestPublishedSlot(
        slot,
        customerName: 'Ravi',
        customerNote: 'My ATM PIN is 1234',
      ),
      throwsA(isA<FormatException>()),
    );

    final req = await AppointmentService.requestPublishedSlot(
      slot,
      customerName: 'Ravi',
    );
    var appointments = await AppointmentService.loadAppointments();
    expect(AppointmentService.remainingSeats(slot, appointments), 0);

    // Staff declines -> seat released
    await AppointmentService.declineBookingRequest(
      req['requestId']!,
      reason: 'Counter closed for maintenance. Please choose another slot.',
    );
    appointments = await AppointmentService.loadAppointments();
    expect(appointments.first['status'], AppointmentService.statusDeclined);
    expect(AppointmentService.remainingSeats(slot, appointments), 1);

    // Re-request & cancel -> seat released
    final req2 = await AppointmentService.requestPublishedSlot(
      slot,
      customerName: 'Kavya',
    );
    appointments = await AppointmentService.loadAppointments();
    expect(AppointmentService.remainingSeats(slot, appointments), 0);

    await AppointmentService.cancel(req2['requestId']!);
    appointments = await AppointmentService.loadAppointments();
    expect(appointments.last['status'], AppointmentService.statusCancelled);
    expect(AppointmentService.remainingSeats(slot, appointments), 1);
  });

  test('Assistant recommends only real published slots with capacity', () async {
    final slot1 = await AppointmentService.publishAvailability(
      serviceType: 'Bank',
      service: 'Cash deposit',
      institution: 'Canara Bank',
      location: 'Jayanagar',
      date: DateTime(2026, 12, 12),
      slot: '09:00–10:00',
      counter: 'Counter 1',
      capacity: 1,
    );
    final slot2 = await AppointmentService.publishAvailability(
      serviceType: 'Bank',
      service: 'Cash deposit',
      institution: 'Canara Bank',
      location: 'Jayanagar',
      date: DateTime(2026, 12, 12),
      slot: '14:00–15:00',
      counter: 'Counter 1',
      capacity: 2,
    );

    // Fill slot1
    await AppointmentService.requestPublishedSlot(slot1, customerName: 'User 1');

    final availability = await AppointmentService.loadAvailability();
    final appointments = await AppointmentService.loadAppointments();

    // Morning has 0 capacity left -> assistant returns null (never invents)
    final morningRec = AppointmentService.recommendBestSlot(
      availability: availability,
      appointments: appointments,
      serviceType: 'Bank',
      service: 'Cash deposit',
      timePreference: 'Morning',
    );
    expect(morningRec, isNull);

    // Afternoon / Any recommends slot2
    final anyRec = AppointmentService.recommendBestSlot(
      availability: availability,
      appointments: appointments,
      serviceType: 'Bank',
      service: 'Cash deposit',
      timePreference: 'Any',
    );
    expect(anyRec?['id'], slot2['id']);
  });
}
