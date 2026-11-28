import '../entities/appointment.dart';

abstract class CareRepository {
  List<Appointment> getAppointments();
  void addAppointment(Appointment appointment);
  void cancelAppointment(int index);
  bool hasAppointment(String professionalName, String timeSlot);
}
