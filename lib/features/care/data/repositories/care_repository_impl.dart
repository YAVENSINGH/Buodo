import 'package:hive_ce/hive.dart';
import '../../../../core/services/hive_init.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/care_repository.dart';

class CareRepositoryImpl implements CareRepository {
  CareRepositoryImpl() {
    _box = Hive.box<Appointment>(HiveInitService.appointmentsBoxName);
  }

  late final Box<Appointment> _box;

  @override
  List<Appointment> getAppointments() => _box.values.toList();

  @override
  void addAppointment(Appointment appointment) {
    if (!hasAppointment(appointment.professionalName, appointment.timeSlot)) {
      _box.add(appointment);
    }
  }

  @override
  void cancelAppointment(int index) {
    if (index >= 0 && index < _box.length) {
      _box.deleteAt(index);
    }
  }

  @override
  bool hasAppointment(String professionalName, String timeSlot) {
    return _box.values.any(
      (a) => a.professionalName == professionalName && a.timeSlot == timeSlot,
    );
  }
}
