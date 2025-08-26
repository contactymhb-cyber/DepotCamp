import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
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
  final GlobalKey<FormState> _formKey = GlobalKey();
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
                (state.client!.referralPlate1 != null ? 1 : 0) +
                (state.client!.referralPlate2 != null ? 1 : 0) +
                (state.client!.referralPlate3 != null ? 1 : 0);
          }
          return SafeArea(
            child: SingleChildScrollView(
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

                    verticalSpace(20),

                    // ==== Title ====
                    Text(
                      'Offre de parrainage',
                      style: CustomTextStyles.font28MainBlueBold,
                      textAlign: TextAlign.center,
                    ),

                    verticalSpace(10),

                    // ==== Description ====
                    Text(
                      'Bienvenue dans notre nouveau programme de parrainage. Déjà 31500,00€ ont été reversés à nos fidèles clients. Une connaissance nous dépose son camping-car et nous le vendons ? Une prime de 500,00€ vous sera reversée. Vous pouvez parrainer autant de fois que vous le désirez.',
                      style: CustomTextStyles.font14GreyRegular,
                      textAlign: TextAlign.start,
                    ),

                    verticalSpace(20),

                    // ==== Input title ====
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
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // ==== Input title ====
                            Text(
                              'Inscrivez ici toutes les plaques d’immatriculation des véhicules potentiellement déposés.',
                              style: CustomTextStyles.font14MainBlueBold
                                  .copyWith(fontSize: 18.sp),
                              textAlign: TextAlign.start,
                            ),

                            verticalSpace(20),

                            // ==== Plate inputs ====
                            Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _buildPlateInput(_plate1Controller),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _buildPlateInput(_plate2Controller),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _buildPlateInput(_plate3Controller),
                            ),

                            // ==== Disclaimer ====
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '*service sans obligation d’achat',
                                style: CustomTextStyles.font14GreyRegular,
                              ),
                            ),

                            verticalSpace(20),

                            // ==== Amount ====
                            Text(
                              _rewardsAmount,
                              style: CustomTextStyles.font28GreenBold,
                            ),

                            verticalSpace(10),

                            // ==== Claim button ====
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          50.r,
                                        ),
                                      ),
                                      backgroundColor:
                                          ColorsManager.mainGreenColor,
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
                                      if (_formKey.currentState!.validate()) {
                                        await context
                                            .read<HomeCubit>()
                                            .updateReferralPlates([
                                              _plate1Controller.text,
                                              _plate2Controller.text,
                                              _plate3Controller.text,
                                            ]);
                                      }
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
                                        return Text("Réclamer mon argent");
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlateInput(TextEditingController controller) {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: ColorsManager.greyColor.withOpacity(0.07),
        border: Border.all(
          color: Colors.black.withOpacity(0.8), // Dark border
          width: 2, // Thicker border
        ),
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
              child: TextFormField(
                controller: controller,
                textAlign: TextAlign.center,
                style: CustomTextStyles.font28GreenBold.copyWith(
                  color: Colors.black,
                ),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validateVehiclePlateOptional,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'XX - XX - XX',
                  hintStyle: CustomTextStyles.font28GreenBold.copyWith(
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ],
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
