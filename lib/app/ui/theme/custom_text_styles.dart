import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors_manager.dart';
import 'font_weight_helper.dart';
import 'package:flutter/material.dart';

class CustomTextStyles {
  // Headings
  static TextStyle font30MainBlueBold = GoogleFonts.poppins(
    fontSize: 30.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );
  static TextStyle font40MainBlueBold = GoogleFonts.poppins(
    fontSize: 40.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );
  static TextStyle font30GreenBold = GoogleFonts.poppins(
    fontSize: 30.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainGreenColor,
  );
  static TextStyle font40GreyBold = GoogleFonts.poppins(
    fontSize: 40.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.greyColor,
  );
  static TextStyle font28DarkGreySemiBold = GoogleFonts.poppins(
    fontSize: 28.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.darkGreyColor,
  );
  static TextStyle font20MainBlueMedium = GoogleFonts.poppins(
    fontSize: 20.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.mainBlueColor,
  );

  // Subtitles
  static TextStyle font18GreyMedium = GoogleFonts.poppins(
    fontSize: 18.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.greyColor.withOpacity(0.6),
  );
  static TextStyle font16GreyMedium = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.greyColor.withOpacity(0.6),
  );
  static TextStyle font14GreyMedium = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.greyColor.withOpacity(0.6),
  );
  static TextStyle font15MainBlueBold = GoogleFonts.poppins(
    fontSize: 15.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );
  static TextStyle font15MainGreenBold = GoogleFonts.poppins(
    fontSize: 15.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainGreenColor,
  );

  // Body
  static TextStyle font16DarkGreyRegular = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.darkGreyColor,
  );
  static TextStyle font16GreyRegular = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.greyColor,
  );
  static TextStyle font14GreyRegular = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.greyColor,
  );
  static TextStyle font12GreyRegular = GoogleFonts.poppins(
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.greyColor,
  );

  // Captions
  static TextStyle font10GreyRegular = GoogleFonts.poppins(
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.greyColor.withOpacity(0.6),
  );
  static TextStyle font10MainBlueRegular = GoogleFonts.poppins(
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.mainBlueColor,
  );

  // Error
  static TextStyle font14RedRegular = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.redColor,
  );
  static TextStyle font16RedBold = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.redColor,
  );

  // Chat
  static TextStyle font16ChatGreenRegular = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.chatGreenColor,
  );

  // Misc
  static TextStyle font20WhiteMedium = GoogleFonts.poppins(
    fontSize: 20.sp,
    fontWeight: FontWeightHelper.medium,
    color: Colors.white,
  );
  static TextStyle font18WhiteRegular = GoogleFonts.poppins(
    fontSize: 18.sp,
    fontWeight: FontWeightHelper.regular,
    color: Colors.white,
  );
  static TextStyle font24WhiteBold = GoogleFonts.poppins(
    fontSize: 24.sp,
    fontWeight: FontWeightHelper.bold,
    color: Colors.white,
  );

}
