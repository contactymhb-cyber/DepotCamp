import "package:auto_route/annotations.dart";
import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/core/presentation/helpers/dialogs.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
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
                  const SizedBox(height: 40),
                  // ==== Logo ====
                  Image.asset(
                    "assets/icons/logo.png",
                    fit: BoxFit.contain,
                    height: 150.h,
                  ),

                  verticalSpace(16),

                  // ==== Ajustez votre prix Card ====
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 0.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 28.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          "Ajustez votre prix",
                          style: GoogleFonts.poppins(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.bold,
                            color: isSold
                                ? Colors.grey[500]
                                : const Color(0xFF5B6D97),
                          ),
                        ),

                        Text(
                          "(somme qui vous sera reversée)",
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF5B6D97),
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
                                shaderCallback: (Rect bounds) =>
                                    const LinearGradient(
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
                                    color: const Color(0xFF6D87D4),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              // Slider with gradient (green → yellow → red)
                              if (_maxPrice != null &&
                                  _currentSliderValue != null)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 26.w,
                                  ),
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 24.h,
                                      activeTrackColor: Colors.transparent,
                                      inactiveTrackColor: Colors.transparent,
                                      thumbColor: Colors.white,
                                      thumbShape: CustomSliderThumbShape(
                                        thumbRadius: 18.r,
                                        borderColor: const Color(0xFF37BC4A),
                                        borderWidth: 4.w,
                                      ),
                                      overlayShape: RoundSliderOverlayShape(
                                        overlayRadius: 0.r,
                                      ),
                                      trackShape: GradientSliderTrackShape(),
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

                              verticalSpace(4),

                              // METTRE À JOUR button (single centered button)
                              SizedBox(
                                width: double.infinity,
                                height: 62,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 32.w,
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
                                          width: 120.w,
                                          height: 22.h,
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        );
                                      }
                                      return Image.asset(
                                        "assets/icons/actualiser.png",
                                      );
                                    },
                                  ),
                                ),
                              ),

                              verticalSpace(4),

                              // Market price text at bottom of card
                              Text(
                                "D'après notre réseau d'experts et de "
                                "concessionnaires, le prix du marché pour "
                                "votre véhicule est de "
                                "${client.marketPrice != null ? client.marketPrice!.toStringAsFixed(0) : (client.sellPrice != null ? client.sellPrice!.toStringAsFixed(0) : '37 000')} euros.",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF5B6D97),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),

                  verticalSpace(16),

                  // ==== Rachat immédiat Card ====
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 0.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 28.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      children: <Widget>[
                        // Title with money bag icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              "Rachat immédiat",
                              style: GoogleFonts.poppins(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.bold,
                                color: isSold
                                    ? Colors.grey[500]
                                    : const Color(0xFF70B944),
                              ),
                            ),
                          ],
                        ),

                        // Price in large green text
                        Row(
                          children: <Widget>[
                            Image.asset(
                              "assets/icons/money-bag-brown.png",
                              width: 72,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatPrice(
                                    client.immediateSellPrice,
                                    fallback: "37,500€*",
                                  )
                                  .replaceAllMapped(
                                    RegExp(r'(\d)(?=(\d{3})+€)'),
                                    (Match m) => '${m[1]} ',
                                  )
                                  .replaceAll('€', ' €*'),
                              style: GoogleFonts.poppins(
                                fontSize: 48.sp,
                                fontWeight: FontWeight.bold,
                                color: isSold
                                    ? Colors.grey[400]
                                    : const Color(0xFF579D43),
                                decoration: isSold
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ],
                        ),

                        // Encaisser button
                        SizedBox(
                          width: double.infinity,
                          height: 72,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(horizontal: 32.w),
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
                                  return SizedBox(
                                    height: 22.h,
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  );
                                }
                                return Image.asset(
                                  "assets/icons/encaisser.png",
                                );
                              },
                            ),
                          ),
                        ),

                        verticalSpace(10),

                        // Description text in green
                        Text(
                          "Envie d'accélérer ? N'attendez plus pour changer de projet et profitez de notre offre de rachat immédiat.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF579D43),
                            height: 1.4,
                          ),
                        ),

                        Text(
                          "*sous réserve d’acceptation de la part de Dépôt Camp.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF579D43),
                            fontStyle: FontStyle.normal,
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

// Custom track shape for gradient slider
class GradientSliderTrackShape extends SliderTrackShape {
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight ?? 4;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );

    final RRect trackRRect = RRect.fromRectAndRadius(
      trackRect,
      const Radius.circular(16),
    );

    // Gradient from green → yellow → red
    final Paint paint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[
          Color(0xFF19B34C), // Green (left/low)
          Color(0xFFEFC552), // Yellow (middle)
          Color(0xFFFF3A31), // Red (right/high)
        ],
        stops: <double>[0.0, 0.5, 1.0],
      ).createShader(trackRect);

    context.canvas.drawRRect(trackRRect, paint);
  }
}
