import 'package:hive_ce/hive.dart';

part 'appointment.g.dart';

@HiveType(typeId: 4)
class Appointment {
  const Appointment({
    required this.professionalName,
    required this.timeSlot,
  });

  @HiveField(0)
  final String professionalName;

  @HiveField(1)
  final String timeSlot;
}
