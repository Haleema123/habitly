
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:material_ui/material_ui.dart';

class MyText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool translate;

  const MyText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.translate = true,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      fontFamily: Appfonts.interFont,
      color: AppColors.ivory,
    );

    final displayedText = translate ? text : text;

    Widget child = Text(
      displayedText,
      style: defaultStyle.merge(style),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );

    if (onTap != null) {
      child = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: child,
      );
    }

    return Padding(
      padding: padding,
      child: child,
    );
  }
}
