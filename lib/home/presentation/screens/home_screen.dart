import "package:auto_route/annotations.dart";
import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/core/presentation/helpers/dialogs.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:depotcamp/home/presentation/widgets/price_gauge_widget.dart";
import "package:depotcamp/home/presentation/widgets/price_level_card_widget.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _sellPriceController = TextEditingController();
  double? _currentSliderValue;
  double? _maxPrice;

  @override
  void dispose() {
    _sellPriceController.dispose();
    super.dispose();
  }

  void _initializeSliderValues(Client client) {
    if (_maxPrice == null && client.sellPrice != null) {
      _maxPrice = client.sellPrice;
      _currentSliderValue = client.sellPrice;
    }
  }

  void _onSliderChanged(double value) {
    setState(() {
      _currentSliderValue = value;
    });
  }

  void _showPriceChangeConfirmation(double newPrice) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing during loading
      builder: (BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
        builder: (BuildContext context, HomeState state) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Title
                Text(
                  "Confirmer le nouveau prix",
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorsManager.mainBlueColor,
                  ),
                ),

                SizedBox(height: 16.h),

                // Divider
                Container(
                  height: 1.h,
                  color: Colors.grey.withValues(alpha: 0.3),
                ),

                SizedBox(height: 20.h),

                // Confirmation text
                Text(
                  "Voulez-vous confirmer votre nouveau prix souhaité ?",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    color: Colors.grey[700],
                  ),
                ),

                SizedBox(height: 16.h),

                // New price display
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: ColorsManager.mainBlueColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    "${newPrice.toStringAsFixed(0)}€",
                    style: GoogleFonts.poppins(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.mainBlueColor,
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // Buttons
                Row(
                  children: <Widget>[
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.updatingSellPrice
                            ? null
                            : () {
                                // Reset slider to original client price value and close dialog
                                setState(() {
                                  _currentSliderValue =
                                      state.client?.sellPrice ?? _maxPrice;
                                });
                                Navigator.of(context).pop();
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: state.updatingSellPrice
                              ? Colors.grey
                              : Colors.red,
                          side: BorderSide(
                            color: state.updatingSellPrice
                                ? Colors.grey
                                : Colors.red,
                            width: 1.5.w,
                          ),
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Text(
                          "Annuler",
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            color: state.updatingSellPrice
                                ? Colors.grey
                                : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 16.w),

                    // Confirm button with loading state
                    Expanded(
                      child: ElevatedButton(
                        onPressed: state.updatingSellPrice
                            ? null
                            : () {
                                context.read<HomeCubit>().updateSellPrice(
                                  newPrice,
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          backgroundColor: state.updatingSellPrice
                              ? Colors.grey[300]
                              : Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                          elevation: 0,
                        ),
                        child: state.updatingSellPrice
                            ? SizedBox(
                                height: 20.h,
                                width: 20.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                "Confirmer",
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      // Close dialog automatically when loading completes successfully
      if (mounted && !context.read<HomeCubit>().state.updatingSellPrice) {
        // Dialog was closed programmatically after successful update
      }
    });
  }

  void _showBoostConfirmationDialog(
    BuildContext context,
    HomeState state,
    Client client,
  ) {
    if (state.priceGauge == null || client.sellPrice == null) return;

    final double currentPrice = client.sellPrice!;
    final double boostPercentage = state.priceGauge!.boostPercentage;
    final double reduction = currentPrice * (boostPercentage / 100);
    final double newPrice = ((currentPrice - reduction) / 100).round() * 100;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => BlocBuilder<HomeCubit, HomeState>(
        builder: (BuildContext context, HomeState state) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Title with icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.flash_on,
                      color: Color(0xFFFFD700),
                      size: 28,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Boost Prix",
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF94B355),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16.h),

                // Divider
                Container(
                  height: 1.h,
                  color: Colors.grey.withValues(alpha: 0.3),
                ),

                SizedBox(height: 20.h),

                // Confirmation message
                Text(
                  "Voulez-vous booster votre prix de vente ?",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 12.h),

                Text(
                  "Votre prix sera réduit de ${boostPercentage.toStringAsFixed(0)}% pour accélérer la vente.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Colors.grey[600],
                  ),
                ),

                SizedBox(height: 20.h),

                // Price comparison
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      // Current price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            "Prix actuel",
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            "${currentPrice.toStringAsFixed(0)}€",
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12.h),

                      // Reduction
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            "Réduction (-${boostPercentage.toStringAsFixed(0)}%)",
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              color: Colors.orange[700],
                            ),
                          ),
                          Text(
                            "-${reduction.toStringAsFixed(0)}€",
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[700],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12.h),

                      // Divider
                      Container(
                        height: 1.h,
                        color: Colors.grey.withValues(alpha: 0.3),
                      ),

                      SizedBox(height: 12.h),

                      // New price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            "Nouveau prix",
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              color: const Color(0xFF94B355),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "${newPrice.toStringAsFixed(0)}€",
                            style: GoogleFonts.poppins(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF94B355),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // Buttons
                Row(
                  children: <Widget>[
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.boostingSellPrice
                            ? null
                            : () => Navigator.of(dialogContext).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: state.boostingSellPrice
                              ? Colors.grey
                              : Colors.grey[700],
                          side: BorderSide(
                            color: state.boostingSellPrice
                                ? Colors.grey
                                : Colors.grey.withValues(alpha: 0.5),
                            width: 1.5.w,
                          ),
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Text(
                          "Annuler",
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            color: state.boostingSellPrice
                                ? Colors.grey
                                : Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 16.w),

                    // Confirm button with loading state
                    Expanded(
                      child: ElevatedButton(
                        onPressed: state.boostingSellPrice
                            ? null
                            : () {
                                context.read<HomeCubit>().boostSellPrice();
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          backgroundColor: state.boostingSellPrice
                              ? Colors.grey[300]
                              : const Color(0xFF94B355),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                          elevation: 0,
                        ),
                        child: state.boostingSellPrice
                            ? SizedBox(
                                height: 20.h,
                                width: 20.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.flash_on,
                                    color: Colors.yellow,
                                    size: 20,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    "Confirmer",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      // Close dialog automatically when boost completes successfully
      if (mounted &&
          !context.read<HomeCubit>().state.boostingSellPrice &&
          Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SingleChildScrollView(
      child: BlocListener<HomeCubit, HomeState>(
        listener: (BuildContext context, HomeState state) {
          if (state.alertSuccess != null) {
            showSuccessSnackbar(context, state.alertSuccess!);
            context.read<HomeCubit>().clearAlerts();
            // Close dialog if it's open and update was successful
            if (Navigator.canPop(context)) {
              Navigator.of(context).pop();
            }
          }
          if (state.alertFailure != null) {
            showErrorSnackbar(context, state.alertFailure!);
            context.read<HomeCubit>().clearAlerts();
          }
          if (state.client != null) {
            _sellPriceController.text =
                state.client!.sellPrice?.toStringAsFixed(0) ?? "";
            // Update slider values when client data changes
            if (state.client!.sellPrice != null) {
              _maxPrice = state.client!.sellPrice;
              _currentSliderValue = state.client!.sellPrice;
            }
          }
        },
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (BuildContext context, HomeState state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.client == null) {
              return const Center(child: Text("Aucun client trouvé"));
            } else {
              _sellPriceController.text =
                  state.client!.sellPrice?.toStringAsFixed(0) ?? "";
              _initializeSliderValues(state.client!);
              return _buildContent(state, state.client!);
            }
          },
        ),
      ),
    ),
  );

  Widget _buildContent(HomeState state, Client client) {
    final bool isSold = client.vehicleStatus == VehicleStatus.vendu;

    // Helper function to format price with fallback
    String formatPrice(double? price, {String fallback = "--"}) {
      if (price == null) return fallback;
      return "${price.toStringAsFixed(0)}€";
    }

    return Stack(
      children: <Widget>[
        SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: isSold ? 60.h : 0,
            ), // Add bottom padding when banner is visible
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 50),
                  // ==== Logo ====
                  Image.asset(
                    "assets/icons/logo.png",
                    fit: BoxFit.contain,
                    height: 150.h,
                  ),

                  verticalSpace(10),

                  // ==== Mon prix souhaité ====
                  Text(
                    "Mon prix souhaité",
                    style: GoogleFonts.poppins(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: isSold
                          ? Colors.grey[500]
                          : ColorsManager.mainBlueColor,
                    ),
                  ),
                  // Removed verticalSpace(10) to eliminate gap between text and card

                  // ==== Price Gauge Section (positioned here, before price display) ====
                  if (!isSold &&
                      state.priceGauge != null &&
                      client.sellPrice != null)
                    Column(
                      children: <Widget>[
                        // Price Level Message Card (green card at top)
                        // Uses getLevelForNeedlePosition to show the message
                        // corresponding to the colored zone the needle is pointing to
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: PriceLevelCardWidget(
                            priceLevel: state.priceGauge!.getLevelForNeedlePosition(
                              _currentSliderValue ?? client.sellPrice!,
                            ),
                          ),
                        ),

                        verticalSpace(20),

                        // Gauge Widget
                        PriceGaugeWidget(
                          currentPrice:
                              _currentSliderValue ?? client.sellPrice!,
                          priceGauge: state.priceGauge!,
                        ),

                        verticalSpace(20),
                      ],
                    ),

                  if (isSold)
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        children: <Widget>[
                          Text(
                            "VÉHICULE VENDU",
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                              letterSpacing: 1.1,
                            ),
                          ),
                          verticalSpace(8),
                          Text(
                            "Félicitations pour votre vente !",
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: <Widget>[
                        // Price display with gradient
                        ShaderMask(
                          shaderCallback: (Rect bounds) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Color(0xFF8FA3C6),
                              // #8FA3C6
                              Color(0xFF8FA3C6),
                              // Same color to create a sharper transition
                              Color(0xFF002DB9),
                              // #6B7BB9
                            ],
                            stops: <double>[0.0, 0.5, 1.0],
                          ).createShader(bounds),
                          blendMode: BlendMode.srcIn,
                          child: Text(
                            formatPrice(
                              _currentSliderValue,
                              fallback: "--,00€*",
                            ),
                            style: GoogleFonts.poppins(
                              fontSize: 50.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // Slider with increased height
                        if (_maxPrice != null && _currentSliderValue != null)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 26.w),
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 12.h,
                                activeTrackColor: const Color(0xFF4A90E2),
                                // Blue color like in image
                                inactiveTrackColor: const Color(0xFFE0E0E0),
                                // Light grey
                                thumbColor: Colors.white,
                                thumbShape: CustomSliderThumbShape(
                                  thumbRadius: 16.r,
                                  borderColor: const Color(0xFF4A90E2),
                                  borderWidth: 3.w,
                                ),
                                overlayShape: RoundSliderOverlayShape(
                                  overlayRadius: 24.r,
                                ),
                                overlayColor: const Color(
                                  0xFF4A90E2,
                                ).withValues(alpha: 0.1),
                                trackShape: const RoundedRectSliderTrackShape(),
                              ),
                              child: Slider(
                                value: _currentSliderValue!,
                                max: _maxPrice!,
                                divisions: (_maxPrice! / 100).round(),
                                onChanged: state.updatingSellPrice
                                    ? null
                                    : _onSliderChanged,
                              ),
                            ),
                          ),

                        verticalSpace(10),

                        // BOOST and ACTUALISER buttons side by side
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            // BOOST Button
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    Color(0xFF94B355), // Green matching card
                                    Color(0xFF7A9944),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 12.h,
                                    horizontal: 20.w,
                                  ),
                                ),
                                onPressed:
                                    state.priceGauge != null &&
                                        !isSold &&
                                        client.sellPrice != null &&
                                        !state.boostingSellPrice
                                    ? () => _showBoostConfirmationDialog(
                                        context,
                                        state,
                                        client,
                                      )
                                    : null,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.flash_on,
                                      size: 20.sp,
                                      color: Colors.yellow,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      "BOOST",
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(width: 12.w),

                            // ACTUALISER Button
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    Color(0xFF94B355), // Green matching card
                                    Color(0xFF7A9944),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: const Color(0xFFB8D68F),
                                  // Lighter green
                                  padding: EdgeInsets.symmetric(
                                    vertical: 12.h,
                                    horizontal: 20.w,
                                  ),
                                ),
                                onPressed:
                                    !isSold && _currentSliderValue != null
                                    ? () {
                                        _showPriceChangeConfirmation(
                                          _currentSliderValue!,
                                        );
                                      }
                                    : null,
                                child: Builder(
                                  builder: (BuildContext context) {
                                    if (state.updatingSellPrice) {
                                      return SizedBox(
                                        width: 100.w,
                                        height: 20.h,
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            color: Color(0xFFB8D68F),
                                            // Lighter green
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      );
                                    }
                                    return Text(
                                      "ACTUALISER",
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            _currentSliderValue ==
                                                state.client?.sellPrice
                                            ? const Color(0xFFB8D68F)
                                            : Colors.white,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                  verticalSpace(12),

                  // Instruction text below buttons
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          "A tout moment, utilisez ce curseur pour ajuster votre prix net vendeur si nécessaire.",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontFamily: "ArialRounded",
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF586B97),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "*prix net vendeur, vous revenant.",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontFamily: "ArialRounded",
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF586B97),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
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
                              color: const Color(
                                0xFF7CB342,
                              ).withValues(alpha: 0.3),
                            ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.grey.withValues(
                            alpha: isSold ? 0.1 : 0.2,
                          ),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: <Widget>[
                        // Rachat immédiat title with green gradient
                        Text(
                          "Rachat immédiat",
                          style: GoogleFonts.poppins(
                            fontSize: 30.sp,
                            fontWeight: FontWeight.w900,
                            color: isSold
                                ? Colors.grey[500]
                                : const Color(0xFF6D6D6D),
                          ),
                        ),
                        verticalSpace(10),
                        Text(
                          formatPrice(
                            client.immediateSellPrice,
                            fallback: "--€*",
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 50.sp,
                            fontWeight: FontWeight.bold,
                            color: isSold
                                ? Colors.grey[400]
                                : const Color(0xFF8D8D8D),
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
                                  : const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: <Color>[
                                        Color(0xFF6EBB3B), // light green
                                        Color(0xFF559E3E), // dark green
                                      ],
                                      stops: <double>[
                                        0.0,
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
                                builder: (BuildContext context) {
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
                          "Attention, votre paiement sera effectué en instantané dans les 24h sur votre compte bancaire.",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontFamily: "ArialRounded",
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF559E3E),
                          ),
                        ),
                        Text(
                          "*sous réserve d’acceptation de la part de Dépôt Camp.",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontFamily: "ArialRounded",
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF559E3E),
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
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  "VÉHICULE VENDU - FÉLICITATIONS !",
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
    return "Le prix est requis";
  }

  // Remove spaces and replace comma with dot for parsing
  final String cleaned = value.replaceAll(" ", "").replaceAll(",", ".");

  final double? price = double.tryParse(cleaned);
  if (price == null) {
    return "Le prix doit être un nombre";
  }

  if (price < 0) {
    return "Le prix ne peut pas être négatif";
  }

  if (price > 999999999) {
    return "Le prix est trop élevé";
  }

  // Check for maximum 2 decimal places
  if (cleaned.contains(".") && cleaned.split(".")[1].length > 2) {
    return "Maximum 2 décimales autorisées";
  }

  return null;
}

class CustomSliderThumbShape extends SliderComponentShape {
  final double thumbRadius;
  final Color borderColor;
  final double borderWidth;

  const CustomSliderThumbShape({
    required this.thumbRadius,
    required this.borderColor,
    required this.borderWidth,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(thumbRadius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    Animation<double>? activationAnimation,
    Animation<double>? enableAnimation,
    bool? isDiscrete,
    TextPainter? labelPainter,
    RenderBox? parentBox,
    SliderThemeData? sliderTheme,
    TextDirection? textDirection,
    double? value,
    double? textScaleFactor,
    Size? sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    // Draw the border
    final Paint borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, thumbRadius, borderPaint);

    // Draw the white center
    final Paint centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, thumbRadius - borderWidth, centerPaint);
  }
}
