
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:material_ui/material_ui.dart';

enum AppButtonVariant {
  primary,
  outlined,
  text,
}

enum AppButtonIconPosition {
  leading,
  trailing,
}

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  final AppButtonVariant variant;
  final Widget? icon;
  final AppButtonIconPosition iconPosition;

  final double? width;
  final double height;
  final double fontSize;
  final double radius;
  final double elevation;

  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final Color? textColor;

  final FontWeight fontWeight;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  final bool isLoading;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.iconPosition = AppButtonIconPosition.leading,
    this.width,
    this.height = 52,
    this.fontSize = 16,
    this.radius = 14,
    this.elevation = 0,
    this.backgroundColor = AppColors.gold,
    this.foregroundColor,
    this.borderColor,
    this.textColor =  AppColors.background,
    this.fontWeight = FontWeight.w600,
    this.padding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 12,
    ),
    this.margin = EdgeInsets.zero,
    this.isLoading = false,
    this.fullWidth = true,
  });

  bool get _isDisabled => onPressed == null || isLoading;


  Color get _foregroundColor {
    if (foregroundColor != null) return foregroundColor!;

    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.background;

      case AppButtonVariant.outlined:
      case AppButtonVariant.text:
        return AppColors.gold;
    }
  }

  Widget _buildChild() {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: _foregroundColor,
        ),
      );
    }

    final label = MyText(
      text: text,
      style: TextStyle(
        fontFamily: Appfonts.interFont,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: textColor,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (icon == null) {
      return label;
    }

    final iconWidget = IconTheme(
      data: IconThemeData(
        color: _foregroundColor,
        size: 20,
      ),
      child: icon!,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (iconPosition == AppButtonIconPosition.leading) ...[
          iconWidget,
          const SizedBox(width: 10),
          label,
        ] else ...[
          label,
          const SizedBox(width: 10),
          iconWidget,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      width: width ?? (fullWidth ? double.infinity : null),
      height: height,
      child: ElevatedButton(
        onPressed: _isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ,
          foregroundColor: _foregroundColor,
          disabledBackgroundColor: AppColors.surface,
          disabledForegroundColor: Colors.grey,
          elevation: elevation,
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: borderColor != null ? BorderSide(color: borderColor!) : BorderSide.none,
          ),
        ),
        child: _buildChild(),
      ),
    );

    return Padding(
      padding: margin,
      child: button,
    );
  }
}
