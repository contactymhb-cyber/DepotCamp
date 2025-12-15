import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/offers/presentation/state/cubit/offer_cubit.dart";
import "package:depotcamp/offers/presentation/state/cubit/offer_state.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class OfferScreen extends StatefulWidget {
  const OfferScreen({super.key});

  @override
  State<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends State<OfferScreen> {
  @override
  void initState() {
    super.initState();
    // Load active offer when screen is initialized
    Future.microtask(() => context.read<OfferCubit>().loadActiveOffer());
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
          body: BlocListener<OfferCubit, OfferState>(
            listener: (BuildContext context, OfferState state) {
              if (state is OfferActionSuccess) {
                showSuccessSnackbar(context, state.message);
                // Navigate to home after successful action
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) {
                    context.router.pushAndPopUntil(
                      const AppHostRoute(),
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
                      const AppHostRoute(),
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
                        const AppHostRoute(),
                        predicate: (_) => false,
                      );
                    }
                  });
                }
              }
            },
            child: BlocBuilder<OfferCubit, OfferState>(
              builder: (BuildContext context, OfferState state) {
                if (state is OfferLoading || state is OfferInitial) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is OfferError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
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
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state is! OfferLoaded &&
                    state is! OfferAccepting &&
                    state is! OfferRejecting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Get offer data from current state or previous state
                final offer = state is OfferLoaded ? state.offer : null;
                final timeRemaining =
                    state is OfferLoaded ? state.timeRemaining : Duration.zero;

                if (offer == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final bool isProcessing =
                    state is OfferAccepting || state is OfferRejecting;

                return SafeArea(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        children: <Widget>[
                          SizedBox(height: 40.h),

                          // Logo
                          Image.asset(
                            "assets/icons/logo.png",
                            height: 80.h,
                            fit: BoxFit.contain,
                          ),

                          SizedBox(height: 32.h),

                          // Illustration (handshake + price)
                          Container(
                            padding: EdgeInsets.all(32.w),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              shape: BoxShape.circle,
                            ),
                            child: Column(
                              children: <Widget>[
                                Icon(
                                  Icons.handshake,
                                  size: 80.sp,
                                  color: ColorsManager.mainGreenColor,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  "Nouvelle offre !",
                                  style: TextStyle(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.bold,
                                    color: ColorsManager.mainGreenColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 32.h),

                          // Price
                          Text(
                            "${offer.price.toStringAsFixed(0)}€",
                            style: TextStyle(
                              fontSize: 56.sp,
                              fontWeight: FontWeight.bold,
                              color: ColorsManager.mainBlueColor,
                            ),
                          ),

                          SizedBox(height: 24.h),

                          // Timer
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              borderRadius: BorderRadius.circular(50.r),
                            ),
                            child: Text(
                              "Plus que ${_formatDuration(timeRemaining)} pour accepter.",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange[800],
                              ),
                            ),
                          ),

                          SizedBox(height: 48.h),

                          // Buttons
                          Row(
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
                                      side: BorderSide(
                                        color: Colors.grey[400]!,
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
                                            child: const CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            "Je décline",
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey[700],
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
                                      backgroundColor: ColorsManager.mainGreenColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(50.r),
                                      ),
                                    ),
                                    child: state is OfferAccepting
                                        ? SizedBox(
                                            height: 24.h,
                                            width: 24.w,
                                            child: const CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                            ),
                                          )
                                        : Text(
                                            "J'accepte !",
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 40.h),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
}
