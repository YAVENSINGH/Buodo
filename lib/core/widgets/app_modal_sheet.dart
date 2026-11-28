import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_extension.dart';

/// Modal bottom sheet styled according to the BUØDO design system.
Future<T?> showAppModalSheet<T>({
  required BuildContext context,
  required Widget child,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.overlayDim,
    builder: (modalContext) {
      final colors = modalContext.buodoColors;
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(modalContext).height * 0.92,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF111215),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
          border: Border.all(color: colors.borderLine, width: 1.0),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(modalContext).bottom,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 34),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF34363C),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  child,
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
