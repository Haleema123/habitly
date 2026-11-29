// ignore: must_be_immutable
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:material_ui/material_ui.dart';

// ignore: must_be_immutable
class MyTextField extends StatefulWidget {
  MyTextField({
    Key? key,
    this.controller,
    this.readonly,
    this.contentVerP,
    this.hint,
    this.label,
    this.onChanged,
    this.isObSecure = false,
    this.marginBottom = 20.0,
    this.maxLines,
    this.isFilled = true,
    this.filledColor,
    this.focusedFilledColor,
    this.fhintColor,
    this.hintColor,
    this.bordercolor,
    this.isright,
    this.radius = 14,
    this.haveLabel = true,
    this.labelSize,
    this.prefixIcon,
    this.suffixtext,
    this.suffixIcon,
    this.suffixTap,
    this.keyboardType,
    this.showFlag,
    this.labelColor,
    this.labelWeight,
    this.validator,
    this.textColor,
    this.isoptional = false,
    this.fbordercolor,
    this.focusedLabelColor,
    this.onTap,
    this.isFloating = false,
    this.hasShadow = false,
    this.contentHorP,
    this.useCountryCodePicker = false,
    this.useOutlinedBorder =
        true, // true for outlined border, false for underline
  }) : super(key: key);
  String? label, hint, suffixtext;
  TextEditingController? controller;
  ValueChanged<String>? onChanged;
  bool? isObSecure,
      isoptional,
      haveLabel,
      isFilled,
      isright,
      useCountryCodePicker,
      showFlag,
      hasShadow,
      isFloating,
      useOutlinedBorder;
  double? marginBottom;
  int? maxLines;
  double? labelSize, radius, contentVerP, contentHorP;
  Widget? suffixIcon;
  Widget? prefixIcon;
  Color? filledColor,
      focusedFilledColor,
      focusedLabelColor,
      hintColor,
      bordercolor,
      fbordercolor,
      fhintColor,
      textColor,
      labelColor;
  FontWeight? labelWeight;
  bool? readonly;
  TextInputType? keyboardType;
  VoidCallback? suffixTap, onTap;
  String? Function(String?)? validator;
  @override
  _MyTextFieldState createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<MyTextField> {
  late FocusNode _focusNode;
  final ValueNotifier<bool> _focusNotifier = ValueNotifier<bool>(false);
  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _focusNotifier.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    _focusNotifier.value = _focusNode.hasFocus;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.marginBottom!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.label != null)
            ValueListenableBuilder(
              valueListenable: _focusNotifier,
              builder: (_, isFocused, child) {
                return Row(
                  children: [
                    MyText(
                      text: widget.label ?? '',
                      padding: EdgeInsetsGeometry.only(bottom: 6),
                      style: TextStyle(
                        fontSize: widget.labelSize ?? 13,
                        fontFamily: Appfonts.interFont,
                        fontWeight: widget.labelWeight ?? FontWeight.w600,
                        color: isFocused
                            ? widget.focusedLabelColor ?? AppColors.gold
                            : widget.labelColor ?? AppColors.muted,
                      ),
                    ),
                    if (widget.isoptional == true)
                      MyText(
                        text: ' (optional)',
                        padding: EdgeInsetsGeometry.only(bottom: 6),
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                  ],
                );
              },
            ),
          ValueListenableBuilder(
            valueListenable: _focusNotifier,
            builder: (_, isFocused, child) {
              return Container(
                decoration: widget.hasShadow == true
                    ? BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xff101828).withOpacity(0.05),
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(
                          widget.radius ?? 14,
                        ),
                      )
                    : null,
                child: TextFormField(
                  readOnly: widget.readonly ?? false,
                  cursorColor: AppColors.ivory,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: widget.keyboardType,
                  maxLines: widget.maxLines ?? 1,
                  controller: widget.controller,
                  onChanged: widget.onChanged,
                  onTapOutside: (event) => _focusNode.unfocus(),
                  textInputAction: TextInputAction.next,
                  obscureText: widget.isObSecure!,
                  obscuringCharacter: '*',
                  style: TextStyle(
                    fontFamily: Appfonts.interFont,
                    fontSize: 14,
                    color: widget.textColor ?? AppColors.ivory,
                    fontWeight: FontWeight.normal,
                  ),
                  validator: widget.validator,
                  textAlign: widget.isright == true
                      ? TextAlign.right
                      : TextAlign.left,
                  focusNode: _focusNode,
                  onTap: widget.onTap,
                  decoration: InputDecoration(
                    labelText: widget.isFloating == true
                        ? widget.hint ?? ''
                        : null,
                    labelStyle: TextStyle(
                      color: widget.hintColor ?? AppColors.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    // label: MyText(
                    //   text: widget.hint ?? '',
                    //   color: widget.hintColor ?? kprimarySubText,
                    //   size: 14,
                    //   weight: FontWeight.normal,
                    //   paddingLeft: 5,
                    // ),
                    suffixIconConstraints: BoxConstraints(
                      minHeight: 20,
                      minWidth: 40,
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minHeight: 20,
                      minWidth: 40,
                    ),
                    prefixIcon: widget.prefixIcon,
                    floatingLabelAlignment: FloatingLabelAlignment.start,
                    floatingLabelStyle: TextStyle(
                      color: isFocused ? AppColors.gold : AppColors.ivory,
                      backgroundColor: AppColors.background,
                      fontSize: 10,
                      fontWeight: FontWeight.normal,
                    ),

                    floatingLabelBehavior: widget.isFloating == true
                        ? FloatingLabelBehavior.auto
                        : FloatingLabelBehavior.never,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: widget.contentHorP ?? 12,
                      vertical: widget.contentVerP ?? 16,
                    ),
                    hintText: widget.hint ?? "",
                    suffixIcon: widget.suffixIcon != null
                        ? GestureDetector(
                            onTap: widget.suffixTap,
                            child: widget.suffixIcon,
                          )
                        : widget.suffixIcon,
                    suffixStyle: TextStyle(
                      fontFamily: Appfonts.interFont,
                      fontSize: 14,
                      color: isFocused ? widget.fhintColor : widget.hintColor,
                    ),
                    suffixText: widget.suffixtext ?? "",
                    hintStyle: TextStyle(
                      fontFamily: Appfonts.interFont,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: isFocused
                          ? widget.fhintColor ?? AppColors.muted
                          : widget.hintColor ?? AppColors.muted,
                    ),
                    filled: true,
                    fillColor: isFocused
                        ? widget.focusedFilledColor ?? AppColors.surface
                        : widget.filledColor ?? AppColors.surface,
                    // Conditional Borders based on user choice
                    enabledBorder: widget.useOutlinedBorder == true
                        ? OutlineInputBorder(
                            borderSide: BorderSide(
                              color: widget.bordercolor ?? AppColors.muted,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(
                              widget.radius ?? 14,
                            ),
                          )
                        : UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: widget.bordercolor ?? AppColors.muted,
                              width: 1,
                            ),
                          ),
                    focusedBorder: widget.useOutlinedBorder == true
                        ? OutlineInputBorder(
                            borderSide: BorderSide(
                              color: widget.fbordercolor ?? AppColors.gold,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(
                              widget.radius ?? 14,
                            ),
                          )
                        : UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.gold,
                              width: 1.5,
                            ),
                          ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
