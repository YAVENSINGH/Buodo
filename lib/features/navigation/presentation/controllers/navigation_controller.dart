import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/app_tab.dart';

class NavigationController extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.echoes;

  void setTab(AppTab tab) {
    state = tab;
  }
}

final navigationControllerProvider =
    NotifierProvider<NavigationController, AppTab>(NavigationController.new);
