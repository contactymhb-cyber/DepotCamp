import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DepotCampTextFormField extends StatelessWidget {
  const DepotCampTextFormField({
    super.key,
    this.contentPadding,
    this.focusedBorder,
    this.enabledBorder,
    this.inputTextStyle,
    this.hintStyle,
    required this.hintText,
    this.isObscureText,
    this.suffixIcon,
    this.backgroundColor,
    this.controller,
    required this.validator, this.prefixIcon,
  });
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final TextStyle? inputTextStyle;
  final TextStyle? hintStyle;
  final String hintText;
  final bool? isObscureText;
  final Widget? suffixIcon;
  final Color? backgroundColor;
  final TextEditingController? controller;
  final Function(String?) validator;
  final Icon? prefixIcon;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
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
        fillColor: backgroundColor ?? ColorsManager.greyColor.withOpacity(0.07),
        filled: true,
      ),
      cursorErrorColor: ColorsManager.redColor,
      obscureText: isObscureText ?? false,
      style: inputTextStyle ?? CustomTextStyles.font14DarkGreyRegular,
      validator: (value) {
        return validator(value);
      },
    );
  }
}
