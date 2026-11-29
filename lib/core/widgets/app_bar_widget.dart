import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:material_ui/material_ui.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MyAppBar({
    super.key,
    this.title,
    this.showBack = true,
    this.backLabel = 'Back',
    this.onBack,
    this.actions,
    this.horizontalPadding = 24,
    this.leadingWidth = 90,
  });

  final String? title;
  final bool showBack;
  final String backLabel;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final double horizontalPadding;
  final double leadingWidth;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: true,
      leadingWidth: showBack ? leadingWidth : 0,
      leading: showBack
          ? Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onBack ??
                    () {
                      if (context.canPop()) context.pop();
                    },
                child: Padding(
                  padding: EdgeInsets.only(left: horizontalPadding),
                  child: MyText(
                    text: backLabel,
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: Appfonts.interFont,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
          : null,
      title: title == null
          ? null
          : MyText(
              text: title!,
              style: TextStyle(
                fontSize: 20,
                fontFamily: Appfonts.playFairFont,
                color: AppColors.ivory,
                fontWeight: FontWeight.bold,
              ),
            ),
      actions: [
        ...?actions,
        SizedBox(width: horizontalPadding),
      ],
    );
  }
}