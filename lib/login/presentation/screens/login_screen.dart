import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/app/presentation/widgets/depot_camp_text_button.dart";
import "package:depotcamp/app/presentation/widgets/depot_camp_text_form_field.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool _obscurePassword = true; // State to track password visibility

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (BuildContext context, AuthState state) {
            state.maybeWhen(
              authenticated: () {
                context.replaceRoute(const AppHostRoute());
              },
              error: (String message) {
                showErrorSnackbar(context, message);
              },
              passwordResetSent: (String message) {
                showSuccessSnackbar(context, message);
              },
              orElse: () {},
            );
          },
          builder: (BuildContext context, AuthState state) {
            final bool isLoading = state.maybeWhen(
              loading: () => true,
              orElse: () => false,
            );

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Form(
                key: formKey,
                child: Column(
                  children: <Widget>[
                    verticalSpace(30),

                    // ==== Logo ====
                    Image.asset(
                      "assets/icons/logo.png",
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
                      autofillHints: const <String>[AutofillHints.email],
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return "Veuillez entrer votre e-mail";
                        }
                        if (!RegExp(r"^[^@]+@[^@]+\.[^@]+").hasMatch(value)) {
                          return "Veuillez entrer un e-mail valide";
                        }
                        return null;
                      },
                    ),

                    verticalSpace(16),

                    DepotCampTextFormField(
                      controller: passwordController,
                      hintText: "Mot de passe",
                      isObscureText: _obscurePassword,
                      autofillHints: const <String>[AutofillHints.password],
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: ColorsManager.mainBlueColor,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      validator: (String? value) {
                        if (value == null || value.isEmpty) {
                          return "Veuillez entrer votre mot de passe";
                        }
                        if (value.length < 6) {
                          return "Le mot de passe doit contenir au moins 6 caractères";
                        }
                        return null;
                      },
                    ),

                    verticalSpace(20),

                    // Align(
                    //   alignment: Alignment.centerRight,
                    //   child: GestureDetector(
                    //     onTap: () {
                    //       Dialogs.showResetPasswordDialog(context);
                    //     },
                    //     child: Text(
                    //       "Mot de passe oublié ?",
                    //       style: CustomTextStyles.font18MainBlueMedium.copyWith(
                    //         decoration: TextDecoration.underline,
                    //         fontSize: 16.sp,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    verticalSpace(20),
                    // ==== Login Button ====
                    DepotCampTextButton(
                      buttonText: isLoading ? "Connexion..." : "Se connecter",
                      backgroundColor: isLoading
                          ? ColorsManager.greyColor.withValues(alpha: .5)
                          : ColorsManager.mainBlueColor,
                      onPressed: isLoading
                          ? () {}
                          : () {
                              if (formKey.currentState!.validate()) {
                                context.read<AuthCubit>().login(
                                  email: emailController.text.trim(),
                                  password: passwordController.text.trim(),
                                );
                              }
                            },
                      textStyle: CustomTextStyles.font18WhiteMedium,
                    ),

                    verticalSpace(30),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
}
