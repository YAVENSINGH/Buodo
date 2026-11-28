import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileController extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;
  void close() => state = false;
}

final profileControllerProvider =
    NotifierProvider<ProfileController, bool>(ProfileController.new);
