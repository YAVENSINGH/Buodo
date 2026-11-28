import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/care_repository_impl.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/care_repository.dart';

final careRepositoryProvider = Provider<CareRepository>((ref) {
  ref.keepAlive();
  return CareRepositoryImpl();
});

class CareController extends Notifier<List<Appointment>> {
  late final CareRepository _repo;

  @override
  List<Appointment> build() {
    _repo = ref.watch(careRepositoryProvider);
    return _repo.getAppointments();
  }

  bool addAppointment(Appointment appt) {
    if (_repo.hasAppointment(appt.professionalName, appt.timeSlot)) {
      return false;
    }
    _repo.addAppointment(appt);
    state = _repo.getAppointments();
    return true;
  }

  void cancelAppointment(int index) {
    _repo.cancelAppointment(index);
    state = _repo.getAppointments();
  }

  bool isBooked(String professionalName, String timeSlot) {
    return _repo.hasAppointment(professionalName, timeSlot);
  }
}

final careControllerProvider =
    NotifierProvider<CareController, List<Appointment>>(CareController.new);
