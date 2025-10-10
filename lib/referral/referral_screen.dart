import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/app/ui/theme/font_weight_helper.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/home/ui/state/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

@RoutePage()
class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  final _plate1Controller = TextEditingController();
  final _plate2Controller = TextEditingController();
  final _plate3Controller = TextEditingController();
  int _platesCount = 0;

  String get _rewardsAmount {
    if (_platesCount == 0) {
      return '00,00€';
    } else if (_platesCount == 1) {
      return '500,00€';
    } else if (_platesCount == 2) {
      return "1000,00€";
    } else {
      return '1500,00€';
    }
  }

  @override
  void dispose() {
    _plate1Controller.dispose();
    _plate2Controller.dispose();
    _plate3Controller.dispose();
    super.dispose();
  }

  void _showPlateDialog(BuildContext context, int plateNumber) {
    String currentPlate = "";
    switch (plateNumber) {
      case 1:
        currentPlate = _plate1Controller.text;
        break;
      case 2:
        currentPlate = _plate2Controller.text;
        break;
      case 3:
        currentPlate = _plate3Controller.text;
        break;
    }

    final TextEditingController dialogController = TextEditingController(
      text: currentPlate,
    );
    final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Text(
                  "Plaque d'immatriculation",
                  style: CustomTextStyles.font18MainBlueMedium.copyWith(
                    fontWeight: FontWeightHelper.bold,
                    fontSize: 20.sp,
                  ),
                ),

                SizedBox(height: 16.h),

                // Divider
                Container(
                  height: 1.h,
                  color: ColorsManager.greyColor.withOpacity(0.3),
                ),

                verticalSpace(15),

                // Instruction text
                Text(
                  'Veuillez entrer la plaque d\'immatriculation :',
                  textAlign: TextAlign.center,
                  style: CustomTextStyles.font16GreyMedium.copyWith(
                    color: ColorsManager.darkGreyColor,
                  ),
                ),

                SizedBox(height: 16.h),

                // Input field
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: dialogController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: validateVehiclePlateOptional,
                    textAlign: TextAlign.center,
                    style: CustomTextStyles.font26DarkGreySemiBold.copyWith(
                      color: Colors.black,
                      fontSize: 22.sp,
                      fontWeight: FontWeightHelper.bold,
                    ),
                    decoration: InputDecoration(
                      hintText: 'AB-123-CD',
                      hintStyle: CustomTextStyles.font26DarkGreySemiBold
                          .copyWith(
                            fontSize: 22.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: ColorsManager.greyColor.withOpacity(0.5),
                          ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: ColorsManager.greyColor.withOpacity(0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: ColorsManager.mainBlueColor,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: ColorsManager.redColor,
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: ColorsManager.redColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // Buttons
                Row(
                  children: [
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
                          if (_formKey.currentState!.validate()) {
                            // Update the appropriate plate controller
                            switch (plateNumber) {
                              case 1:
                                _plate1Controller.text = dialogController.text;
                                break;
                              case 2:
                                _plate2Controller.text = dialogController.text;
                                break;
                              case 3:
                                _plate3Controller.text = dialogController.text;
                                break;
                            }
                            Navigator.of(context).pop();

                            // Call API to update plates
                            context.read<HomeCubit>().updateReferralPlates([
                              _plate1Controller.text,
                              _plate2Controller.text,
                              _plate3Controller.text,
                            ]);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          backgroundColor: ColorsManager.mainGreenColor,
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.client != null) {
            _plate1Controller.text = state.client!.referralPlate1 ?? "";
            _plate2Controller.text = state.client!.referralPlate2 ?? "";
            _plate3Controller.text = state.client!.referralPlate3 ?? "";
            _platesCount =
                (state.client!.referralPlate1 != null &&
                        state.client!.referralPlate1!.isNotEmpty
                    ? 1
                    : 0) +
                (state.client!.referralPlate2 != null &&
                        state.client!.referralPlate2!.isNotEmpty
                    ? 1
                    : 0) +
                (state.client!.referralPlate3 != null &&
                        state.client!.referralPlate3!.isNotEmpty
                    ? 1
                    : 0);
          }
          return SafeArea(
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 0.h, 24.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // ==== Logo ====
                        Image.asset(
                          'assets/icons/logo.png',
                          fit: BoxFit.contain,
                          height: 150.h,
                        ),

                        verticalSpace(15),

                        // ==== Title ====
                        Text(
                          'Offre de parrainage',
                          style: CustomTextStyles.font28MainBlueBold,
                          textAlign: TextAlign.center,
                        ),

                        verticalSpace(10),

                        // ==== Description ====
                        Text(
                          'Bienvenue dans notre nouveau programme de parrainage. Une connaissance nous dépose son camping-car et nous le vendons ? Une prime de 500,00€ vous sera reversée. Vous pouvez parrainer autant de fois que vous le désirez.',
                          style: CustomTextStyles.font14GreyRegular.copyWith(
                            fontSize: 15.sp,
                          ),
                          textAlign: TextAlign.start,
                        ),

                        verticalSpace(15),

                        // ==== Input container ====
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.3),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // ==== Input title ====
                              Text(
                                'Inscrivez ici toutes les plaques d\'immatriculation des véhicules potentiellement déposés.',
                                style: CustomTextStyles.font14MainBlueBold
                                    .copyWith(fontSize: 16.sp),
                                textAlign: TextAlign.start,
                              ),

                              verticalSpace(15),

                              // ==== Plate inputs as clickable items ====
                              Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _buildPlateItem(
                                  _plate1Controller.text,
                                  1,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _buildPlateItem(
                                  _plate2Controller.text,
                                  2,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _buildPlateItem(
                                  _plate3Controller.text,
                                  3,
                                ),
                              ),

                              // ==== Disclaimer ====
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '*service gratuit',
                                  style: CustomTextStyles.font14GreyRegular
                                      .copyWith(fontSize: 15.sp),
                                ),
                              ),

                              // ==== Amount ====
                              Text(
                                _rewardsAmount,
                                style: CustomTextStyles.font28GreenBold
                                    .copyWith(fontSize: 36.sp),
                              ),

                              verticalSpace(10),

                              // ==== Claim button ====
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 25.w,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFFACDB7F), // light green
                                            Color(
                                              0xFFACDB7F,
                                            ), // keep the same color a bit longer
                                            Color(0xFF48B243), // dark green
                                          ],
                                          stops: [
                                            0.0,
                                            0.5,
                                            2.0,
                                          ], // <- makes the "line" sharper
                                        ),
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(
                                          50.r,
                                        ),
                                      ),
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              50.r,
                                            ),
                                          ),
                                          backgroundColor: Colors
                                              .transparent, // Changed to transparent
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                            horizontal: 24,
                                          ),
                                          textStyle: GoogleFonts.poppins(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        onPressed: () async {
                                          await context
                                              .read<HomeCubit>()
                                              .updateReferralPlates([
                                                _plate1Controller.text,
                                                _plate2Controller.text,
                                                _plate3Controller.text,
                                              ]);
                                        },
                                        child: Builder(
                                          builder: (context) {
                                            if (state.updatingReferrals) {
                                              return const CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                                constraints:
                                                    BoxConstraints.tightFor(
                                                      width: 24,
                                                      height: 24,
                                                    ),
                                              );
                                            }
                                            return Text("Enregistrer");
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ==== People Image - Bottom Right ====
                Positioned(
                  bottom: 10.h,
                  right: -30.w,
                  child: Image.asset(
                    'assets/images/people.png',
                    width: 150.w,
                    height: 150.h,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlateItem(String plateValue, int plateNumber) {
    return GestureDetector(
      onTap: () {
        _showPlateDialog(context, plateNumber);
      },
      child: Container(
        height: 60.h,
        decoration: BoxDecoration(
          color: ColorsManager.greyColor.withOpacity(0.07),
          border: Border.all(color: Colors.black.withOpacity(0.8), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 60.h,
              color: Color(0xFF002DB9),
              alignment: Alignment.center,
              child: Image.asset(
                'assets/icons/eu_stars.png',
                fit: BoxFit.contain,
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Center(
                  child: Text(
                    plateValue.isNotEmpty ? plateValue : 'XX-XXX-XX',
                    style: plateValue.isNotEmpty
                        ? CustomTextStyles.font28GreenBold.copyWith(
                            color: Colors.black,
                          )
                        : CustomTextStyles.font28MainBlueBold.copyWith(
                            color: Colors.black.withOpacity(0.5),
                          ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String? validateVehiclePlateFrance(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'La plaque d\'immatriculation est requise';
  }

  String cleaned = value.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

  // New format: AA-123-AA or old format: 1234 AA 12
  final newPlateRegex = RegExp(r'^[A-Z]{2}\d{3}[A-Z]{2}$');
  final oldPlateRegex = RegExp(r'^\d{1,4}[A-Z]{2,3}\d{2}$');

  if (!newPlateRegex.hasMatch(cleaned) && !oldPlateRegex.hasMatch(cleaned)) {
    return 'Format de plaque invalide (ex: AB-123-CD)';
  }
  return null;
}

String? validateVehiclePlateOptional(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null; // Optional field
  }
  return validateVehiclePlateFrance(value);
}
