import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/font_weight_helper.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

class CustomTextStyles {
  // Headings
  static TextStyle font28MainBlueBold = GoogleFonts.poppins(
    fontSize: 28.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );
  static TextStyle font36MainBlueBold = GoogleFonts.poppins(
    fontSize: 36.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );
  static TextStyle font28GreenBold = GoogleFonts.poppins(
    fontSize: 28.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainGreenColor,
  );
  static TextStyle font36GreyBold = GoogleFonts.poppins(
    fontSize: 36.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.greyColor,
  );
  static TextStyle font26DarkGreySemiBold = GoogleFonts.poppins(
    fontSize: 26.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.darkGreyColor,
  );
  static TextStyle font18MainBlueMedium = GoogleFonts.poppins(
    fontSize: 18.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.mainBlueColor,
  );

  // Subtitles
  static TextStyle font16GreyMedium = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.greyColor.withValues(alpha: 0.6),
  );
  static TextStyle font14GreyMedium = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.greyColor.withValues(alpha: 0.6),
  );
  static TextStyle font14MainBlueBold = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );
  static TextStyle font14MainGreenBold = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainGreenColor,
  );

  // Body
  static TextStyle font14DarkGreyRegular = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.darkGreyColor,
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
    color: ColorsManager.greyColor.withValues(alpha: 0.6),
  );
  static TextStyle font10MainBlueRegular = GoogleFonts.poppins(
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.mainBlueColor,
  );

  // Error
  static TextStyle font12RedRegular = GoogleFonts.poppins(
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.redColor,
  );
  static TextStyle font14RedBold = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.redColor,
  );

  // Chat
  static TextStyle font14ChatGreenRegular = GoogleFonts.poppins(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.chatGreenColor,
  );

  // Misc
  static TextStyle font18WhiteMedium = GoogleFonts.poppins(
    fontSize: 18.sp,
    fontWeight: FontWeightHelper.medium,
    color: Colors.white,
  );
  static TextStyle font16WhiteRegular = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.regular,
    color: Colors.white,
  );
  static TextStyle font22WhiteBold = GoogleFonts.poppins(
    fontSize: 22.sp,
    fontWeight: FontWeightHelper.bold,
    color: Colors.white,
  );

  static TextStyle font22MainBlueBold = GoogleFonts.poppins(
    fontSize: 22.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );

  static TextStyle font18MainBlueBold = GoogleFonts.poppins(
    fontSize: 18.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );

  static TextStyle font16MainBlueBold = GoogleFonts.poppins(
    fontSize: 16.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.mainBlueColor,
  );
}
