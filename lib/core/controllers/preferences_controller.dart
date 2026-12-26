import 'package:buodo/core/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PreferencesController extends Notifier<String> {
  @override
  String build() {
    final service = ref.watch(preferencesServiceProvider);
    return service.getAccent();
  }

  Future<void> setAccent(String accent) async {
    final service = ref.read(preferencesServiceProvider);
    await service.saveAccent(accent);
    state = accent.trim();
  }
}

final preferencesControllerProvider =
    NotifierProvider<PreferencesController, String>(PreferencesController.new);
