import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class DepotCampTextFormField extends StatelessWidget {
  const DepotCampTextFormField({
    required this.hintText,
    required this.validator,
    super.key,
    this.autofillHints,
    this.contentPadding,
    this.focusedBorder,
    this.enabledBorder,
    this.inputTextStyle,
    this.hintStyle,
    this.isObscureText,
    this.suffixIcon,
    this.backgroundColor,
    this.controller,
    this.prefixIcon,
  });

  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final TextStyle? inputTextStyle;
  final TextStyle? hintStyle;
  final List<String>? autofillHints;
  final String hintText;
  final bool? isObscureText;
  final Widget? suffixIcon;
  final Color? backgroundColor;
  final TextEditingController? controller;
  final FormFieldValidator<String?> validator;
  final Icon? prefixIcon;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofillHints: autofillHints,
    decoration: InputDecoration(
      prefixIcon: prefixIcon,
      isDense: true,
      contentPadding:
          contentPadding ??
          EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      focusedBorder:
          focusedBorder ??
          OutlineInputBorder(
            borderSide: BorderSide(
              color: ColorsManager.mainBlueColor,
              width: 2.w,
            ),
            borderRadius: BorderRadius.circular(20.r),
          ),
      enabledBorder:
          enabledBorder ??
          OutlineInputBorder(
            borderSide: BorderSide(
              color: ColorsManager.mainBlueColor,
              width: 2.w,
            ),
            borderRadius: BorderRadius.circular(20.r),
          ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2.5.w),
        borderRadius: BorderRadius.circular(20.r),
      ),
      errorStyle: CustomTextStyles.font12RedRegular,
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2.5.w),
        borderRadius: BorderRadius.circular(20.r),
      ),
      hintStyle: hintStyle ?? CustomTextStyles.font14GreyMedium,
      hintText: hintText,
      suffixIcon: suffixIcon,
      fillColor:
          backgroundColor ?? ColorsManager.greyColor.withValues(alpha: 0.07),
      filled: true,
    ),
    cursorErrorColor: ColorsManager.redColor,
    obscureText: isObscureText ?? false,
    style: inputTextStyle ?? CustomTextStyles.font14DarkGreyRegular,
    validator: validator,
  );
}
