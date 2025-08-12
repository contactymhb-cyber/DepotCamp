import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/app/ui/widgets/depot_camp_text_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  final _plateControllers = List.generate(3, (_) => TextEditingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black, size: 28),
          onPressed: () {},
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 0.h, 24.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ==== Logo ====
                Image.asset('assets/icons/logo.png', fit: BoxFit.contain),

                verticalSpace(20),

                // ==== Title ====
                Text(
                  'Offre de parrainage',
                  style: CustomTextStyles.font30MainBlueBold,
                  textAlign: TextAlign.center,
                ),

                verticalSpace(10),

                // ==== Description ====
                Text(
                  'Bienvenue dans notre nouveau programme de parrainage. Déjà 31500,00€ ont été reversés à nos fidèles clients. Une connaissance nous dépose son camping-car et nous le vendons ? Une prime de 500,00€ vous sera reversée. Vous pouvez parrainer autant de fois que vous le désirez.',
                  style: CustomTextStyles.font16GreyRegular,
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
                  child: Column(
                    children: [
                      // ==== Input title ====
                      Text(
                        'Inscrivez ici toutes les plaques d’immatriculation des véhicules potentiellement déposés.',
                        style: CustomTextStyles.font15MainBlueBold.copyWith(
                          fontSize: 18.sp,
                        ),
                        textAlign: TextAlign.start,
                      ),

                      verticalSpace(20),

                      // ==== Plate inputs ====
                      for (var controller in _plateControllers)
                        Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildPlateInput(controller),
                        ),

                      // ==== Disclaimer ====
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '*service sans obligation d’achat',
                          style: CustomTextStyles.font16GreyRegular,
                        ),
                      ),

                      verticalSpace(20),

                      // ==== Amount ====
                      Text('500,00€', style: CustomTextStyles.font30GreenBold),

                      verticalSpace(10),

                      // ==== Claim button ====
                      DepotCampTextButton(
                        buttonText: "Réclamer mon argent",
                        onPressed: () {},
                        borderRadius: 50.r,
                        buttonWidth: MediaQuery.of(context).size.width * 0.8,
                        buttonHeight: 50.h,
                        backgroundColor: ColorsManager.mainGreenColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlateInput(TextEditingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorsManager.greyColor.withOpacity(0.1),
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
            height: 70.h,
            decoration: BoxDecoration(color: Color(0xFF002DB9)),
            alignment: Alignment.center,
            child: Image.asset(
              'assets/icons/eu_stars.png',
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: TextField(
                controller: controller,
                textAlign: TextAlign.center,
                style: CustomTextStyles.font16DarkGreyRegular.copyWith(
                  fontSize: 18.sp,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'XX - XX - XX',
                  hintStyle: CustomTextStyles.font30GreenBold.copyWith(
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
