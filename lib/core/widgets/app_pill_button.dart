import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_extension.dart';
import '../theme/app_typography.dart';

enum AppPillButtonVariant {
  primary,
  ghost,
}

class AppPillButton extends StatelessWidget {
  const AppPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppPillButtonVariant.primary,
    this.isFullWidth = false,
    this.isSmall = false,
    this.customBackgroundColor,
    this.customTextColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final AppPillButtonVariant variant;
  final bool isFullWidth;
  final bool isSmall;
  final Color? customBackgroundColor;
  final Color? customTextColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;

    final Color bgColor = customBackgroundColor ??
        (variant == AppPillButtonVariant.primary
            ? colors.accent
            : colors.buttonDefault);

    final Color textColor = customTextColor ??
        (variant == AppPillButtonVariant.primary
            ? AppColors.textDark
            : colors.textSecondary);

    final double height = isSmall ? 42.0 : 56.0;
    final EdgeInsets padding = isSmall
        ? const EdgeInsets.symmetric(horizontal: 18.0)
        : const EdgeInsets.symmetric(horizontal: 28.0);
    final TextStyle textStyle = isSmall
        ? AppTypography.pillSmallText.copyWith(color: textColor)
        : AppTypography.pillText.copyWith(color: textColor);

    final Widget buttonContent = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            style: textStyle,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          width: isFullWidth ? double.infinity : null,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: buttonContent,
        ),
      ),
    );
  }
}
