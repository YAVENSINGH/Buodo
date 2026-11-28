import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class ToastState {
  const ToastState({this.message, this.isVisible = false});
  final String? message;
  final bool isVisible;
}

class ToastNotifier extends Notifier<ToastState> {
  Timer? _timer;

  @override
  ToastState build() => const ToastState();

  void show(String message) {
    _timer?.cancel();
    state = ToastState(message: message, isVisible: true);
    _timer = Timer(const Duration(milliseconds: 2200), () {
      state = ToastState(message: state.message, isVisible: false);
    });
  }
}

final toastProvider = NotifierProvider<ToastNotifier, ToastState>(ToastNotifier.new);

class AppToastOverlay extends ConsumerWidget {
  const AppToastOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toastState = ref.watch(toastProvider);

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      top: toastState.isVisible ? 18.0 : -90.0,
      left: 20,
      right: 20,
      child: Center(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: toastState.isVisible ? 1.0 : 0.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.activeNavBackground,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              toastState.message ?? '',
              textAlign: TextAlign.center,
              style: AppTypography.chipText.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
