import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_extension.dart';
import '../theme/app_typography.dart';

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.isSelected,
    this.onTap,
    this.dotColor,
    this.customActiveColor,
    this.padding,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color? dotColor;
  final Color? customActiveColor;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;

    final Color activeColor = customActiveColor ?? colors.accent;
    final Color bgColor = isSelected ? activeColor : colors.surfaceCardSecondary;
    final Color borderColor = isSelected ? activeColor : colors.borderLine;
    final Color textColor = isSelected ? AppColors.textDark : colors.textSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppTypography.chipText.copyWith(color: textColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
