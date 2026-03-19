import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/app/presentation/theme/font_weight_helper.dart";
import "package:depotcamp/home/presentation/screens/home_screen.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class Dialogs {
  static void showPriceConfirmationDialog(
    BuildContext context,
    double sellPrice, {
    required final void Function()? onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Title
                Text(
                  "Confirmation de prix",
                  style: CustomTextStyles.font18MainBlueMedium.copyWith(
                    fontWeight: FontWeightHelper.bold,
                    fontSize: 20.sp,
                  ),
                ),

                SizedBox(height: 16.h),

                // Divider
                Container(
                  height: 1.h,
                  color: ColorsManager.greyColor.withValues(alpha: 0.3),
                ),

                SizedBox(height: 20.h),

                // Message
                Text(
                  "Je confirme que je souhaite modifier mon prix net vendeur à",
                  textAlign: TextAlign.center,
                  style: CustomTextStyles.font16GreyMedium.copyWith(
                    color: ColorsManager.darkGreyColor,
                  ),
                ),

                SizedBox(height: 8.h),

                // Price
                Text(
                  "${sellPrice.toStringAsFixed(0)}€",
                  style: CustomTextStyles.font26DarkGreySemiBold.copyWith(
                    color: ColorsManager.mainBlueColor,
                    fontSize: 28.sp,
                    fontWeight: FontWeightHelper.bold,
                  ),
                ),

                SizedBox(height: 24.h),

                // Buttons
                Row(
                  children: <Widget>[
                    // Refuse Button (in red)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ColorsManager.redColor,
                          side: BorderSide(
                            color: ColorsManager.redColor,
                            width: 1.5.w,
                          ),
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Text(
                          "Refuser",
                          style: CustomTextStyles.font16GreyMedium.copyWith(
                            color: ColorsManager.redColor,
                            fontWeight: FontWeightHelper.semiBold,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 16.w),

                    // Accept Button (in green)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onConfirm,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "Accepter",
                          style: CustomTextStyles.font16GreyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeightHelper.semiBold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    );
  }

  static void showSellConfirmationDialog(
    BuildContext context,
    double offerPrice, {
    required final void Function()? onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Title
                Text(
                  "Confirmation de vente",
                  style: CustomTextStyles.font18MainBlueMedium.copyWith(
                    fontWeight: FontWeightHelper.bold,
                    fontSize: 20.sp,
                  ),
                ),

                SizedBox(height: 16.h),

                // Divider
                Container(
                  height: 1.h,
                  color: ColorsManager.greyColor.withValues(alpha: 0.3),
                ),

                SizedBox(height: 20.h),

                // Message
                Text(
                  "Je confirme que je souhaite vendre mon véhicule au prix net vendeur de",
                  textAlign: TextAlign.center,
                  style: CustomTextStyles.font16GreyMedium.copyWith(
                    color: ColorsManager.darkGreyColor,
                  ),
                ),

                SizedBox(height: 8.h),

                // Price
                Text(
                  "${offerPrice.toStringAsFixed(0)}€",
                  style: CustomTextStyles.font26DarkGreySemiBold.copyWith(
                    color: ColorsManager.mainBlueColor,
                    fontSize: 28.sp,
                    fontWeight: FontWeightHelper.bold,
                  ),
                ),

                SizedBox(height: 24.h),

                // Buttons
                Row(
                  children: <Widget>[
                    // Refuse Button (in red)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ColorsManager.redColor,
                          side: BorderSide(
                            color: ColorsManager.redColor,
                            width: 1.5.w,
                          ),
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Text(
                          "Refuser",
                          style: CustomTextStyles.font16GreyMedium.copyWith(
                            color: ColorsManager.redColor,
                            fontWeight: FontWeightHelper.semiBold,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 16.w),

                    // Accept Button (in green)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onConfirm,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "Accepter",
                          style: CustomTextStyles.font16GreyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeightHelper.semiBold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    );
  }

  static void showPriceDialog(BuildContext context, num currentPrice) {
    final TextEditingController dialogController = TextEditingController(
      text: currentPrice.toStringAsFixed(0),
    );
    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Title
                Text(
                  "Modifier mon prix souhaité",
                  style: CustomTextStyles.font18MainBlueMedium.copyWith(
                    fontWeight: FontWeightHelper.bold,
                    fontSize: 20.sp,
                  ),
                ),

                SizedBox(height: 16.h),

                // Divider
                Container(
                  height: 1.h,
                  color: ColorsManager.greyColor.withValues(alpha: 0.3),
                ),

                SizedBox(height: 20.h),

                // Instruction text
                Text(
                  "Veuillez entrer votre nouveau prix net vendeur :",
                  textAlign: TextAlign.center,
                  style: CustomTextStyles.font16GreyMedium.copyWith(
                    color: ColorsManager.darkGreyColor,
                  ),
                ),

                SizedBox(height: 16.h),

                // Input field
                Form(
                  key: dialogFormKey,
                  child: TextFormField(
                    controller: dialogController,
                    keyboardType: TextInputType.number,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: validatePrice,
                    textAlign: TextAlign.center,
                    style: CustomTextStyles.font26DarkGreySemiBold.copyWith(
                      color: ColorsManager.mainBlueColor,
                      fontSize: 28.sp,
                      fontWeight: FontWeightHelper.bold,
                    ),
                    decoration: InputDecoration(
                      suffixText: "€",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: ColorsManager.greyColor.withValues(alpha: 0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(
                          color: ColorsManager.mainBlueColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // Buttons
                Row(
                  children: <Widget>[
                    // Cancel button (red)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ColorsManager.redColor,
                          side: BorderSide(
                            color: ColorsManager.redColor,
                            width: 1.5.w,
                          ),
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Text(
                          "Annuler",
                          style: CustomTextStyles.font16GreyMedium.copyWith(
                            color: ColorsManager.redColor,
                            fontWeight: FontWeightHelper.semiBold,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 16.w),

                    // Confirm button (green)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (dialogFormKey.currentState!.validate()) {
                            final num? value = num.tryParse(
                              dialogController.text.trim(),
                            );
                            if (value != null) {
                              Navigator.pop(context);
                              context.read<HomeCubit>().updateSellPrice(
                                value.toDouble(),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "Confirmer",
                          style: CustomTextStyles.font16GreyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeightHelper.semiBold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    );
  }

  static void showResetPasswordDialog(BuildContext context) {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController emailController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
          builder: (BuildContext context, setState) {
            Future<void> submitForm() async {
              if (formKey.currentState!.validate()) {
                setState(() => isLoading = true);
                await context.read<AuthCubit>().resetPassword(
                  emailController.text,
                );
                setState(() => isLoading = false);
                Navigator.pop(dialogContext);
              }
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Title
                    Text(
                      "Réinitialiser le mot de passe",
                      style: CustomTextStyles.font18MainBlueMedium.copyWith(
                        fontWeight: FontWeightHelper.bold,
                        fontSize: 20.sp,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Divider
                    Container(
                      height: 1.h,
                      color: ColorsManager.greyColor.withValues(alpha: 0.3),
                    ),

                    SizedBox(height: 20.h),

                    // Instruction
                    Text(
                      "Saisissez votre adresse e-mail pour recevoir un lien de réinitialisation de mot de passe.",
                      textAlign: TextAlign.center,
                      style: CustomTextStyles.font16GreyMedium.copyWith(
                        color: ColorsManager.darkGreyColor,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Email field
                    Form(
                      key: formKey,
                      child: TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return "L'adresse e-mail est requise";
                          }
                          if (!RegExp(
                            r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
                          ).hasMatch(value)) {
                            return "Veuillez saisir une adresse e-mail valide";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "Adresse e-mail",
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                              color: ColorsManager.mainBlueColor,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Buttons
                    Row(
                      children: <Widget>[
                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.of(dialogContext).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ColorsManager.redColor,
                              side: BorderSide(
                                color: ColorsManager.redColor,
                                width: 1.5.w,
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                            ),
                            child: Text(
                              "Annuler",
                              style: CustomTextStyles.font16GreyMedium.copyWith(
                                color: ColorsManager.redColor,
                                fontWeight: FontWeightHelper.semiBold,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 16.w),

                        // Confirm button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isLoading ? null : submitForm,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              backgroundColor: ColorsManager.mainBlueColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                              elevation: 0,
                            ),
                            child: isLoading
                                ? SizedBox(
                                    width: 20.w,
                                    height: 20.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    "Envoyer",
                                    style: CustomTextStyles.font16GreyMedium
                                        .copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeightHelper.semiBold,
                                        ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
    );
  }
}
