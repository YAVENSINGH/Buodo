import 'package:buodo/core/services/hive_init.dart';
import 'package:buodo/core/services/preferences_services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  final box = Hive.box<dynamic>(HiveInitService.preferenceBoxName);

  return PreferencesService(box);
});
