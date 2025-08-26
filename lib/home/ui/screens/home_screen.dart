import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/repository/client.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/core/ui/helpers/dialogs.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/home/ui/state/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController _sellPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadClient();
  }

  void _showSnackBarSuccess(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSnackBarFailure(String failure) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(failure)));
  }

  @override
  void dispose() {
    _sellPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocListener<HomeCubit, HomeState>(
          listener: (context, state) {
            if (state.alertSuccess != null) {
              _showSnackBarSuccess(state.alertSuccess!);
              context.read<HomeCubit>().clearAlerts();
            }
            if (state.alertFailure != null) {
              _showSnackBarFailure(state.alertFailure!);
              context.read<HomeCubit>().clearAlerts();
            }
            if (state.client != null) {
              _sellPriceController.text =
                  state.client!.sellPrice?.toStringAsFixed(0) ?? '';
            }
          },
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              if (state.client == null) {
                return Center(child: Text("Aucun client trouvé"));
              } else {
                _sellPriceController.text =
                    state.client!.sellPrice?.toStringAsFixed(0) ?? '';
                return _buildContent(state, state.client!);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(HomeState state, Client client) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            // ==== Logo ====
            Image.asset(
              'assets/icons/logo.png',
              fit: BoxFit.contain,
              height: 150.h,
            ),

            verticalSpace(10),

            // ==== Mon prix souhaité ====
            Text(
              'Mon prix souhaité',
              style: CustomTextStyles.font28MainBlueBold,
            ),
            verticalSpace(10),

            // Text(
            //   '${client.sellPrice?.toStringAsFixed(0)},00€*',
            //   style: CustomTextStyles.font36MainBlueBold,
            // ),
            // verticalSpace(8),
            Form(
              key: _formKey,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * .4,
                  child: TextFormField(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: validatePrice,
                    controller: _sellPriceController,
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w800,
                      color: ColorsManager.mainBlueColor,
                    ),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      // labelText: 'Prix souhaité',
                      labelStyle: CustomTextStyles.font14MainBlueBold,
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      suffix: Text(
                        "€",
                        style: TextStyle(color: ColorsManager.mainBlueColor),
                      ),
                      // border: OutlineInputBorder(
                      //   borderRadius: BorderRadius.circular(32.r),
                      //   borderSide: const BorderSide(
                      //     color: Colors.grey,
                      //     width: 2,
                      //   ),
                      // ),
                      // focusedBorder: OutlineInputBorder(
                      //   borderRadius: BorderRadius.circular(32.r),
                      //   borderSide: const BorderSide(
                      //     color: ColorsManager.mainBlueColor,
                      //     width: 2,
                      //   ),
                      // ),
                    ),
                  ),
                ),
              ),
            ),

            // Slider
            // Padding(
            //   padding: EdgeInsets.symmetric(horizontal: 10.w),
            //   child: SliderTheme(
            //     data: SliderTheme.of(context).copyWith(
            //       activeTrackColor: const Color(0xFF003366),
            //       inactiveTrackColor: Colors.grey[300],
            //       thumbColor: const Color(0xFF003366),
            //       overlayColor: const Color(0x33003366),
            //     ),
            //     child: Slider(
            //       value: _currentPrice,
            //       min: 20000,
            //       max: client.sellPrice ?? 100000,
            //       // current Firestore value, cannot increase
            //       divisions: ((client.sellPrice ?? 0) - 20000).toInt(),
            //       // optional for steps
            //       onChanged: (value) {
            //         setState(() {
            //           _currentPrice = value;
            //         });
            //       },
            //     ),
            //   ),
            // ),
            verticalSpace(10),

            // Actualiser button
            SizedBox(
              width: 200,
              child: TextButton(
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  backgroundColor: ColorsManager.mainGreenColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 24,
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Dialogs.showPriceConfirmationDialog(
                    context,
                    num.tryParse(_sellPriceController.text)?.toDouble() ?? 0.0,
                    onConfirm: () {
                      Navigator.of(context).pop();
                      context.read<HomeCubit>().updateSellPrice(
                        num.tryParse(_sellPriceController.text)?.toDouble() ??
                            0.0,
                      );
                    },
                  );
                },
                child: Builder(
                  builder: (context) {
                    if (state.updatingSellPrice) {
                      return const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                        constraints: BoxConstraints.tightFor(
                          width: 24,
                          height: 24,
                        ),
                      );
                    }
                    return Text("ACTUALISER");
                  },
                ),
              ),
            ),

            verticalSpace(20),

            // Instruction text
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                'A tout moment, utilisez ce curseur pour ajuster votre prix net vendeur si nécessaire.\n*prix net vendeur, vous revenant.',
                textAlign: TextAlign.start,
                style: CustomTextStyles.font14MainBlueBold,
              ),
            ),

            verticalSpace(20),

            // ==== Rachat immédiat box ====
            Container(
              width: double.infinity,
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              padding: EdgeInsets.all(20.w),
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
                  Text(
                    'Rachat immédiat',
                    style: CustomTextStyles.font28GreenBold,
                  ),
                  verticalSpace(10),
                  Text(
                    '${client.immediateSellPrice?.toStringAsFixed(0)}€*',
                    style: CustomTextStyles.font36GreyBold,
                  ),
                  verticalSpace(10),

                  SizedBox(
                    width: 200,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50.r),
                        ),
                        backgroundColor: ColorsManager.mainGreenColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 24,
                        ),
                        textStyle: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () {
                        Dialogs.showSellConfirmationDialog(
                          context,
                          client.immediateSellPrice ?? 0,
                          onConfirm: () {
                            Navigator.of(context).pop();
                            context.read<HomeCubit>().acceptImmediateSell();
                          },
                        );
                      },
                      child: Builder(
                        builder: (context) {
                          if (state.acceptingImmediateSell) {
                            return const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                              constraints: BoxConstraints.tightFor(
                                width: 24,
                                height: 24,
                              ),
                            );
                          }
                          return Text("VENDRE");
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            verticalSpace(20),

            // Footer note
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                'Attention, votre paiement sera effectué en instantané dans les 24h sur votre compte bancaire.\n*prix net vendeur, vous revenant.',
                textAlign: TextAlign.start,
                style: CustomTextStyles.font14MainGreenBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String? validatePrice(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Le prix est requis';
  }

  // Remove spaces and replace comma with dot for parsing
  String cleaned = value.replaceAll(' ', '').replaceAll(',', '.');

  final price = double.tryParse(cleaned);
  if (price == null) {
    return 'Le prix doit être un nombre';
  }

  if (price < 0) {
    return 'Le prix ne peut pas être négatif';
  }

  if (price > 999999999) {
    return 'Le prix est trop élevé';
  }

  // Check for maximum 2 decimal places
  if (cleaned.contains('.') && cleaned.split('.')[1].length > 2) {
    return 'Maximum 2 décimales autorisées';
  }

  return null;
}
