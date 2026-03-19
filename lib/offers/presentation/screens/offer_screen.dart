import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/offers/domain/entities/offer.dart";
import "package:depotcamp/offers/presentation/state/cubit/offer_cubit.dart";
import "package:depotcamp/offers/presentation/state/cubit/offer_state.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

@RoutePage()
class OfferScreen extends StatefulWidget {
  final String? notificationId;
  final String? clientUid;

  const OfferScreen({super.key, this.notificationId, this.clientUid});

  @override
  State<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends State<OfferScreen> {
  @override
  void initState() {
    super.initState();
    // Load active offer when screen is initialized
    Future.microtask(() => context.read<OfferCubit>().loadActiveOffer());

    // Mark notification as read after screen is displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markNotificationAsRead();
    });
  }

  void _markNotificationAsRead() {
    if (widget.notificationId != null &&
        widget.notificationId!.isNotEmpty &&
        widget.clientUid != null &&
        widget.clientUid!.isNotEmpty) {
      NotificationService.markNotificationAsRead(
        widget.notificationId!,
        widget.clientUid!,
      );
    }
  }

  String _formatDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
    } else {
      return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false, // Block back navigation
    child: Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Background image (outside SafeArea to fill entire screen)
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              "assets/icons/offer_background.png",
              fit: BoxFit.cover,
            ),
          ),

          // Content with SafeArea
          SafeArea(
            child: BlocListener<OfferCubit, OfferState>(
              listener: (BuildContext context, OfferState state) {
                if (state is OfferActionSuccess) {
                  showSuccessSnackbar(context, state.message);
                  // Navigate to home after successful action
                  Future.delayed(const Duration(seconds: 2), () {
                    if (mounted) {
                      context.router.pushAndPopUntil(
                        AppHostRoute(),
                        predicate: (_) => false,
                      );
                    }
                  });
                } else if (state is OfferExpired) {
                  showSuccessSnackbar(context, "Cette offre a expiré");
                  // Navigate to home after expiration
                  Future.delayed(const Duration(seconds: 2), () {
                    if (mounted) {
                      context.router.pushAndPopUntil(
                        AppHostRoute(),
                        predicate: (_) => false,
                      );
                    }
                  });
                } else if (state is OfferError) {
                  showErrorSnackbar(context, state.message);
                  // If no active offer, navigate to home
                  if (state.message.contains("Aucune offre active")) {
                    Future.delayed(const Duration(seconds: 2), () {
                      if (mounted) {
                        context.router.pushAndPopUntil(
                          AppHostRoute(),
                          predicate: (_) => false,
                        );
                      }
                    });
                  }
                } else if (state is OfferActionError) {
                  showErrorSnackbar(context, state.message);
                }
              },
              child: BlocBuilder<OfferCubit, OfferState>(
                builder: (BuildContext context, OfferState state) {
                  if (state is OfferLoading || state is OfferInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is OfferError) {
                    return Center(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 24.w),
                        padding: EdgeInsets.all(24.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.error_outline,
                              size: 64.sp,
                              color: Colors.red,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            SizedBox(
                              width: double.infinity,
                              height: 50.h,
                              child: ElevatedButton(
                                onPressed: () => context.read<OfferCubit>().loadActiveOffer(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF7FA859),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50.r),
                                  ),
                                ),
                                child: Text(
                                  "RÉESSAYER",
                                  style: GoogleFonts.oswald(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is! OfferLoaded &&
                      state is! OfferAccepting &&
                      state is! OfferRejecting &&
                      state is! OfferActionError) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Get offer data from current state or previous state
                  final Offer? offer = state is OfferLoaded
                      ? state.offer
                      : (state is OfferActionError ? state.offer : null);
                  final Duration timeRemaining = state is OfferLoaded
                      ? state.timeRemaining
                      : (state is OfferActionError ? state.timeRemaining : Duration.zero);

                  if (offer == null) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final bool isProcessing =
                      state is OfferAccepting || state is OfferRejecting;

                  return Column(
                    children: <Widget>[
                      // Scrollable content area
                      Expanded(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              children: <Widget>[
                                SizedBox(height: 40.h),

                                // Logo
                                Image.asset(
                                  "assets/icons/logo-nobg.png",
                                  height: 200.h,
                                  width: 200.w,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Price card and countdown (32px above buttons)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Price in dark badge with "Nouvelle offre!" inside (Custom bubble shape)
                            Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                CustomPaint(
                                  painter: _OfferBubblePainter(),
                                  child: Container(
                                    padding: EdgeInsets.only(
                                      left: 32.w,
                                      right: 32.w,
                                      top: 20.h,
                                      bottom:
                                          32.h, // Extra padding for the tail
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        // "Nouvelle offre !" text
                                        Text(
                                          "Nouvelle offre !",
                                          style: GoogleFonts.oswald(
                                            fontSize: 24.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        // Price
                                        Text(
                                          "${offer.price.toStringAsFixed(0)}€",
                                          style: GoogleFonts.poppins(
                                            fontSize: 48.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Illustration (handshake in circle)
                                Positioned(
                                  top: -74,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withAlpha(100),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 4,
                                        ),
                                      ),
                                      child: Image.asset(
                                        "assets/icons/handshake.png",
                                        width: 56.w,
                                        height: 56.w,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 16.h),

                            // Timer
                            Text(
                              "Plus que ${_formatDuration(timeRemaining)} pour accepter.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.oswald(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                shadows: const <Shadow>[
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 32.h),

                      // Fixed buttons at bottom
                      Padding(
                        padding: EdgeInsets.only(
                          left: 24.w,
                          right: 24.w,
                          bottom: 32.h,
                        ),
                        child: Row(
                          children: <Widget>[
                            // Decline button
                            Expanded(
                              child: SizedBox(
                                height: 56.h,
                                child: OutlinedButton(
                                  onPressed: isProcessing
                                      ? null
                                      : () => context
                                            .read<OfferCubit>()
                                            .rejectOffer(offer.offerId),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: BorderSide(
                                      color: Colors.grey[300]!,
                                      width: 2.w,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(50.r),
                                    ),
                                  ),
                                  child: state is OfferRejecting
                                      ? SizedBox(
                                          height: 24.h,
                                          width: 24.w,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                        )
                                      : Text(
                                          "Je décline",
                                          style: GoogleFonts.oswald(
                                            fontSize: 26.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF8B8B8B),
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            SizedBox(width: 16.w),

                            // Accept button
                            Expanded(
                              child: SizedBox(
                                height: 56.h,
                                child: ElevatedButton(
                                  onPressed: isProcessing
                                      ? null
                                      : () => context
                                            .read<OfferCubit>()
                                            .acceptOffer(offer.offerId),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(50.r),
                                    ),
                                  ),
                                  child: state is OfferAccepting
                                      ? SizedBox(
                                          height: 24.h,
                                          width: 24.w,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                        )
                                      : Text(
                                          "J'accepte !",
                                          style: GoogleFonts.oswald(
                                            fontSize: 26.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF7FA859),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ), // Close BlocListener
          ), // Close SafeArea
        ], // Close Stack children
      ), // Close Stack
    ), // Close Scaffold
  ); // Close PopScope
}

// Custom painter for speech bubble shape
class _OfferBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.black.withAlpha(140)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path path = Path();

    const double radius = 12.0;
    const double tailWidth = 24.0;
    const double tailHeight = 12.0;

    // Start from top left, going clockwise
    path
      ..moveTo(radius, 0)
      // Top edge
      ..lineTo(size.width - radius, 0)
      // Top right corner
      ..arcToPoint(
        Offset(size.width, radius),
        radius: const Radius.circular(radius),
      )
      // Right edge (stop before the tail area at bottom)
      ..lineTo(size.width, size.height - tailHeight - radius)
      // Bottom right corner
      ..arcToPoint(
        Offset(size.width - radius, size.height - tailHeight),
        radius: const Radius.circular(radius),
      )
      // Bottom edge to tail (right side)
      ..lineTo(tailWidth, size.height - tailHeight)
      // Tail pointing down (center bottom)
      ..lineTo(0, size.height + tailHeight)
      ..lineTo(0, size.height - tailHeight)
      // Bottom edge to left (left side of tail)
      ..lineTo(0, radius)
      // Bottom left corner
      ..arcToPoint(
        Offset(0, size.height - tailHeight - radius),
        radius: const Radius.circular(radius),
      )
      // Left edge
      ..lineTo(0, radius)
      // Top left corner
      ..arcToPoint(Offset(radius, 0), radius: const Radius.circular(radius))
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
