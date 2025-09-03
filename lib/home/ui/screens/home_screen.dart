import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/repository/client.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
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
  final TextEditingController _sellPriceController = TextEditingController();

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
      body: SingleChildScrollView(
        child: SafeArea(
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
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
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
      ),
    );
  }

  Widget _buildContent(HomeState state, Client client) {
    final bool isSold = client.vehicleStatus == VehicleStatus.vendu;

    // Helper function to format price with fallback
    String formatPrice(double? price, {String fallback = '--'}) {
      if (price == null) return fallback;
      return '${price.toStringAsFixed(0)}€';
    }

    return Stack(
      children: [
        SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: isSold ? 60.h : 0,
            ), // Add bottom padding when banner is visible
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
                    style: GoogleFonts.poppins(
                      fontSize: 30.sp,
                      fontWeight: FontWeight.bold,
                      color: isSold
                          ? Colors.grey[500]
                          : ColorsManager.mainBlueColor,
                    ),
                  ),
                  verticalSpace(10),
                  if (isSold)
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'VÉHICULE VENDU',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                              letterSpacing: 1.1,
                            ),
                          ),
                          verticalSpace(8),
                          Text(
                            'Félicitations pour votre vente !',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF8FA3C6), // #8FA3C6
                          Color(
                            0xFF8FA3C6,
                          ), // Same color to create a sharper transition
                          Color(0xFF002DB9), // #6B7BB9
                        ],
                        stops: [0.0, 0.5, 1.0],
                      ).createShader(bounds),
                      blendMode: BlendMode.srcIn,
                      child: Text(
                        formatPrice(client.sellPrice, fallback: '--,00€*'),
                        style: GoogleFonts.poppins(
                          fontSize: 50.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  verticalSpace(10),

                  // Actualiser button
                  SizedBox(
                    width: 200,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isSold
                            ? null
                            : LinearGradient(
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
                                  1.0,
                                ], // <- makes the "line" sharper
                              ),
                        color: isSold ? Colors.grey[300] : null,
                        borderRadius: BorderRadius.circular(50.r),
                      ),

                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: isSold
                              ? Colors.grey[500]
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 24,
                          ),
                          textStyle: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: isSold
                            ? null
                            : () {
                                Dialogs.showPriceDialog(
                                  context,
                                  client.sellPrice ?? 0,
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
                            return Text(
                              "ACTUALISER",
                              style: TextStyle(
                                color: isSold ? Colors.grey[500] : Colors.white,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  verticalSpace(20),

                  // Instruction text - Always visible
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      'A tout moment, utilisez ce curseur pour ajuster votre prix net vendeur si nécessaire.\n*prix net vendeur, vous revenant.',
                      textAlign: TextAlign.start,
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: ColorsManager.mainBlueColor,
                      ),
                    ),
                  ),

                  verticalSpace(20),

                  // ==== Rachat immédiat box ====
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: isSold ? Colors.grey[50] : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: isSold
                          ? Border.all(color: Colors.grey[300]!)
                          : Border.all(
                              color: Color(0xFF7CB342).withOpacity(0.3),
                            ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(isSold ? 0.1 : 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Rachat immédiat title with green gradient
                        Text(
                          'Rachat immédiat',
                          style: GoogleFonts.poppins(
                            fontSize: 30.sp,
                            fontWeight: FontWeight.bold,
                            color: isSold
                                ? Colors.grey[500]
                                : ColorsManager.mainGreenColor,
                          ),
                        ),
                        verticalSpace(10),
                        Text(
                          formatPrice(
                            client.immediateSellPrice,
                            fallback: '--€*',
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 50.sp,
                            fontWeight: FontWeight.bold,
                            color: isSold
                                ? Colors.grey[400]
                                : Color(0xFF9E9E9E),
                            decoration: isSold
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        verticalSpace(10),

                        SizedBox(
                          width: 200.w,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: isSold
                                  ? null
                                  : LinearGradient(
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
                              color: isSold ? Colors.grey[300] : null,
                              borderRadius: BorderRadius.circular(50.r),
                            ),
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: isSold
                                    ? Colors.grey[500]
                                    : Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 24,
                                ),
                                textStyle: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: isSold
                                  ? null
                                  : () {
                                      Dialogs.showSellConfirmationDialog(
                                        context,
                                        client.immediateSellPrice ?? 0,
                                        onConfirm: () {
                                          Navigator.of(context).pop();
                                          context
                                              .read<HomeCubit>()
                                              .acceptImmediateSell();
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
                                  return Text(
                                    "VENDRE",
                                    style: TextStyle(
                                      color: isSold
                                          ? Colors.grey[500]
                                          : Colors.white,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        verticalSpace(20),

                        // Moved footer note inside the container
                        Text(
                          'Attention, votre paiement sera effectué en instantané dans les 24h sur votre compte bancaire.\n*prix net vendeur, vous revenant.',
                          textAlign: TextAlign.start,
                          style: GoogleFonts.poppins(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: ColorsManager.mainGreenColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  verticalSpace(30),
                ],
              ),
            ),
          ),
        ),

        // Sold overlay banner at the very bottom if vehicle is sold
        if (isSold)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              decoration: BoxDecoration(
                color: Colors.red,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'VÉHICULE VENDU - FÉLICITATIONS !',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
          ),
      ],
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
