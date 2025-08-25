import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/app/ui/widgets/depot_camp_text_button.dart';
import 'package:depotcamp/core/ui/helpers/dialogs.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocListener<HomeCubit, HomeState>(
          listener: (context, state) {
            state.whenOrNull(
              priceUpdated: (newPrice) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Prix mis à jour : ${newPrice.toStringAsFixed(0)}€",
                    ),
                  ),
                );
              },
              sellAccepted: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Rachat immédiat accepté !")),
                );
              },
              error: (msg) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(msg)));
              },
            );
          },
          child: BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (previous, current) {
              // Do not rebuild for transient states that are handled by the listener.
              return current.maybeWhen(
                priceUpdated: (_) => false,
                sellAccepted: () => false,
                orElse: () => true,
              );
            },
            builder: (context, state) {
              return state.maybeWhen(
                initial: () =>
                    _buildContent(offerPrice: 34500, sellPrice: _currentPrice),
                loading: () =>
                    _buildContent(offerPrice: 34500, sellPrice: _currentPrice),
                error: (msg) => Center(child: Text(msg)),
                loaded: (offerPrice, sellPrice) {
                  _currentPrice = sellPrice ?? _currentPrice;
                  return _buildContent(
                    offerPrice: offerPrice ?? 34500,
                    sellPrice: _currentPrice,
                  );
                },
                orElse: () => Container(),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent({
    required double offerPrice,
    required double sellPrice,
  }) {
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
              '${sellPrice.toStringAsFixed(0)},00€*',
              style: CustomTextStyles.font36MainBlueBold,
            ),
            verticalSpace(8),

            // Slider
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFF003366),
                  inactiveTrackColor: Colors.grey[300],
                  thumbColor: const Color(0xFF003366),
                  overlayColor: const Color(0x33003366),
                ),
                child: Slider(
                  value: _currentPrice,
                  min: 20000,
                  max: sellPrice, // current Firestore value, cannot increase
                  divisions: (sellPrice - 20000).toInt(), // optional for steps
                  onChanged: (value) {
                    setState(() {
                      _currentPrice = value;
                    });
                  },
                ),
              ),
            ),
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
                    '${offerPrice.toStringAsFixed(0)}€*',
                    style: CustomTextStyles.font36GreyBold,
                  ),
                  verticalSpace(10),
                  DepotCampTextButton(
                    buttonText: "VENDRE",
                    onPressed: () {
                      Dialogs.showSellConfirmationDialog(
                        context,
                        offerPrice,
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
