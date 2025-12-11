import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:flutter/material.dart";

@RoutePage()
class AnomalyDetectorScreen extends StatelessWidget {
  const AnomalyDetectorScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: Text(
            "Détecteur d'anomalie",
            style: CustomTextStyles.font18MainBlueBold.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: ColorsManager.mainBlueColor,
          elevation: 0.5,
          centerTitle: true,
        ),
        body: Center(
          child: Text(
            "Détecteur d'anomalie\n(À venir)",
            style: CustomTextStyles.font16GreyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
}
