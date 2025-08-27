import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class ModeScreen extends StatefulWidget {
  const ModeScreen({super.key});

  @override
  State<ModeScreen> createState() => _ModeScreenState();
}

class _ModeScreenState extends State<ModeScreen> {
  bool _modeHivernage = true;
  bool _chargeComplete = false;
  bool _testEtancheite = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                  'Gestionnaire de cellule',
                  style: CustomTextStyles.font28MainBlueBold,
                  textAlign: TextAlign.center,
                ),
                verticalSpace(6),
                Text(
                  'Alertez nos techniciens et gérez votre cellule comme si vous y étiez !',
                  style: CustomTextStyles.font14MainBlueBold.copyWith(
                    fontSize: 18.sp,
                    color: ColorsManager.lightBlueColor,
                  ),
                  textAlign: TextAlign.center,
                ),

                verticalSpace(20),

                // ==== Mode hivernage ====
                _buildToggleTile(
                  icon: 'assets/icons/snowflake.png',
                  title: 'Mode hivernage*',
                  description:
                      'Ce mode vous permet de solliciter nos techniciens à mettre votre véhicule en hivernage.',
                  value: _modeHivernage,
                  onChanged: (val) {
                    setState(() {
                      _modeHivernage = val;
                    });
                  },
                ),

                verticalSpace(16),

                // ==== Charge complète ====
                _buildToggleTile(
                  icon: 'assets/icons/charge.png',
                  title: 'Charge complète*',
                  description:
                      'Ce mode vous permet de solliciter nos techniciens à mettre vos batteries cellule en charge.',
                  value: _chargeComplete,
                  onChanged: (val) {
                    setState(() {
                      _chargeComplete = val;
                    });
                  },
                ),

                verticalSpace(16),

                // ==== Test étanchéité ====
                _buildToggleTile(
                  icon: 'assets/icons/drops.png',
                  title: 'Test étanchéité*',
                  description:
                      'Des forts orages ? Un doute ? Demandez à nos techniciens de se rendre dans votre camping-car afin d’effectuer un rapide contrôle.',
                  value: _testEtancheite,
                  onChanged: (val) {
                    setState(() {
                      _testEtancheite = val;
                    });
                  },
                ),

                verticalSpace(20),

                // ==== Footer note ====
                Text(
                  '*Une fois cochée, la demande est aussitôt à nos techniciens qui s’occuperont de votre demande dans les plus brefs délais. Nous vous garantissons la bonne exécution de votre demande sous un délai maximum de 5 jours ouvrés.',
                  style: CustomTextStyles.font14GreyRegular,
                  textAlign: TextAlign.start,
                ),

                verticalSpace(20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required String icon,
    required String title,
    required String description,
    required bool value,
    required Function(bool) onChanged,
    Color activeColor = ColorsManager.mainGreenColor,
  }) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Image.asset(icon, width: 100.w, height: 100.w),

          horizontalSpace(12),

          // Title + Description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: CustomTextStyles.font14GreyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: ColorsManager.darkGreyColor,
                          fontSize: 18.sp,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Switch(
                      value: value,
                      onChanged: onChanged,
                      activeColor: Colors.white, // Thumb color when ON
                      inactiveThumbColor: Colors.white, // Thumb color when OFF
                      activeTrackColor: activeColor, // Track color when ON
                      inactiveTrackColor: ColorsManager.greyColor.withOpacity(
                        0.3,
                      ), // Track when OFF
                      trackOutlineColor: WidgetStateProperty.all(
                        Colors.transparent,
                      ),
                      thumbIcon: WidgetStateProperty.resolveWith<Icon?>((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return const Icon(
                            Icons.check,
                            color: ColorsManager.mainGreenColor,
                          );
                        }
                        return const Icon(
                          Icons.close,
                          color: ColorsManager.greyColor,
                        );
                      }),
                    ),
                  ],
                ),
                Text(description, style: CustomTextStyles.font14GreyRegular),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
