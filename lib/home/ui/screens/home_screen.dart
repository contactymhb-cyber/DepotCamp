import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/repository/client.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/app/ui/widgets/depot_camp_text_button.dart';
import 'package:depotcamp/core/ui/helpers/dialogs.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/home/ui/state/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _currentPrice = 39000;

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
          },
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              if (state.client == null) {
                return Center(child: Text("Aucun client trouvé"));
              } else {
                return _buildContent(state.client!);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(Client client) {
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
            Text(
              '${client.sellPrice?.toStringAsFixed(0)},00€*',
              style: CustomTextStyles.font36MainBlueBold,
            ),
            verticalSpace(8),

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
            DepotCampTextButton(
              buttonText: "ACTUALISER",
              onPressed: () {
                Dialogs.showPriceConfirmationDialog(
                  context,
                  _currentPrice,
                  onConfirm: () {
                    Navigator.of(context).pop();
                    context.read<HomeCubit>().updateSellPrice(_currentPrice);
                  },
                );
              },
              borderRadius: 50.r,
              buttonWidth: MediaQuery.of(context).size.width * 0.5,
              buttonHeight: 50.h,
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
                  DepotCampTextButton(
                    buttonText: "VENDRE",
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
                    borderRadius: 50.r,
                    buttonWidth: MediaQuery.of(context).size.width * 0.5,
                    buttonHeight: 50.h,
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
