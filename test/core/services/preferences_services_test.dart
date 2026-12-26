import 'dart:io';
import 'dart:math';

import 'package:buodo/core/services/preferences_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late PreferencesService service;
  late Box<dynamic> box;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp();

    Hive.init(tempDir.path);

    box = await Hive.openBox<dynamic>('test_preferences');

    service = PreferencesService(box);
  });

  tearDown(() async {
    await box.close();
    await tempDir.delete(recursive: true);
  });

  test('Default accent should be auto', () {
    final result = service.getAccent();

    expect(result, 'auto');
  });

  test('Should save and retrieve accent', () async {
    await service.saveAccent('blue');

    final result = service.getAccent();

    expect(result, 'blue');
  });
  test('Should reject empty accent', () async {
    await expectLater(service.saveAccent(''), throwsArgumentError);
  });

  test('Default accent should be zero', () {
    final result = service.getStreak();

    expect(result, 0);
  });

  test('Should save and retrieve streak', () async {
    await service.saveStreak(5);

    final result = service.getStreak();

    expect(result, 5);
  });

  test('Should reject empty accent', () async {
    await expectLater(service.saveStreak(-1), throwsArgumentError);
  });
}
