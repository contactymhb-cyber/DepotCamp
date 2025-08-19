import 'package:auto_route/auto_route.dart';
import 'package:depotcamp/app/ui/widgets/depot_camp_text_button.dart';
import 'package:depotcamp/app/ui/widgets/depot_camp_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';

import '../../../app/ui/router/app_router.gr.dart';

@RoutePage()
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              verticalSpace(30),

              // ==== Logo ====
              Image.asset(
                'assets/icons/logo.png',
                fit: BoxFit.contain,
                height: 150.h,
              ),

              verticalSpace(60),

              // ==== Title ====
              Text(
                "Connexion",
                style: CustomTextStyles.font36MainBlueBold,
                textAlign: TextAlign.start,
              ),

              verticalSpace(10),

              // ==== Subtitle ====
              Text(
                "Veuillez entrer vos informations pour continuer",
                style: CustomTextStyles.font14GreyMedium,
                textAlign: TextAlign.start,
              ),

              verticalSpace(30),

              // ==== Email Field ====
              DepotCampTextFormField(
                controller: emailController,
                hintText: "Adresse e-mail",
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez entrer votre e-mail";
                  }
                  // simple email pattern check
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return "Veuillez entrer un e-mail valide";
                  }
                  return null;
                },
              ),

              verticalSpace(16),

              DepotCampTextFormField(
                controller: passwordController,
                hintText: "Mot de passe",
                isObscureText: true,
                suffixIcon: Icon(
                  Icons.lock,
                  color: ColorsManager.mainBlueColor,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez entrer votre mot de passe";
                  }
                  if (value.length < 6) {
                    return "Le mot de passe doit contenir au moins 6 caractères";
                  }
                  return null;
                },
              ),

              verticalSpace(10),

              // ==== Forgot Password ====
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    "Mot de passe oublié ?",
                    style: CustomTextStyles.font14GreyMedium.copyWith(
                      color: ColorsManager.mainBlueColor,
                    ),
                  ),
                ),
              ),

              verticalSpace(20),

              // ==== Login Button ====
              // Inside your LoginScreen build method, replace the old button with this:
              DepotCampTextButton(
                buttonText: "Se connecter",
                backgroundColor: ColorsManager.mainBlueColor,

                onPressed: () => context.pushRoute(AppHostRoute()),
                textStyle: CustomTextStyles.font18WhiteMedium,
              ),

              verticalSpace(20),

              // ==== Register Link ====
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Pas encore de compte ?",
                    style: CustomTextStyles.font14GreyMedium,
                  ),
                  horizontalSpace(5),
                  GestureDetector(
                    onTap: () {},
                    child: Text(
                      "S'inscrire",
                      style: CustomTextStyles.font14GreyMedium.copyWith(
                        color: ColorsManager.mainBlueColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              verticalSpace(30),
            ],
          ),
        ),
      ),
    );
  }
}
