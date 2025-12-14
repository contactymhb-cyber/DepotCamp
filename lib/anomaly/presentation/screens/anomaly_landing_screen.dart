import "dart:async";
import "dart:math";

import "package:auto_route/auto_route.dart";
import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:depotcamp/anomaly/presentation/screens/anomalies_report_screen.dart";
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_cubit.dart";
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_state.dart";
import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/services/crashlytics_service.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

@RoutePage()
class AnomalyLandingScreen extends StatefulWidget {
  const AnomalyLandingScreen({super.key});

  @override
  State<AnomalyLandingScreen> createState() => _AnomalyLandingScreenState();
}

class _AnomalyLandingScreenState extends State<AnomalyLandingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _magnifierAnimation;
  final Random _random = Random();
  String? _clientUid;
  List<Anomaly>? _fetchedAnomalies;
  bool _isFetching = true;
  bool _hasAnomalies = false;
  Timer? _animationTimer;
  StreamSubscription? _cubitSubscription;

  // Button animation controller
  bool _shouldAnimateButton = false;
  int _animationCount = 0;

  @override
  void initState() {
    super.initState();
    _clientUid = context.read<AuthCubit>().currentUser?.uid;

    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Start with magnifier at center
    _magnifierAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: _getRandomPosition(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Start animation loop
    _startAnimationLoop();

    // Start fetching anomalies
    _fetchAnomalies();

    // Log screen view
    getIt<AnalyticsService>().logScreenView(screenName: "Anomaly Landing Screen");
  }

  void _startAnimationLoop() {
    _animationController.forward().then((_) {
      if (_isFetching && mounted) {
        // Generate new random position
        setState(() {
          _magnifierAnimation = Tween<Offset>(
            begin: _magnifierAnimation.value,
            end: _getRandomPosition(),
          ).animate(CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ));
        });
        _animationController.reset();
        _startAnimationLoop();
      } else if (mounted) {
        // Fetch complete, return to center
        _returnToCenter();
      }
    });
  }

  Offset _getRandomPosition() {
    // Generate random positions around the car
    // Range: -0.3 to 0.3 for smooth movement within visible area
    final double dx = (_random.nextDouble() - 0.5) * 0.6;
    final double dy = (_random.nextDouble() - 0.5) * 0.6;
    return Offset(dx, dy);
  }

  void _returnToCenter() {
    setState(() {
      _magnifierAnimation = Tween<Offset>(
        begin: _magnifierAnimation.value,
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ));
    });
    _animationController.reset();
    _animationController.forward();
  }

  Future<void> _fetchAnomalies() async {
    if (_clientUid == null) return;

    try {
      // Load anomalies
      context.read<AnomalyCubit>().loadAnomalies(_clientUid!);

      // Listen to cubit state changes
      _cubitSubscription = context.read<AnomalyCubit>().stream.listen((state) {
        state.maybeWhen(
          loaded: (anomalies, unreadCount) {
            if (mounted) {
              setState(() {
                _fetchedAnomalies = anomalies;
                _hasAnomalies = anomalies.isNotEmpty;
                _isFetching = false;
              });

              // Trigger button animation if anomalies found
              if (_hasAnomalies) {
                Future.delayed(const Duration(seconds: 1), () {
                  if (mounted) {
                    setState(() {
                      _shouldAnimateButton = true;
                      _animationCount = 0; // Reset counter
                    });
                  }
                });
              }
            }
          },
          error: (message) {
            if (mounted) {
              setState(() {
                _isFetching = false;
                _hasAnomalies = false;
              });
            }
          },
          orElse: () {},
        );
      });
    } catch (e, stack) {
      getIt<CrashlyticsService>().logError(
        e,
        stack,
        reason: "Failed to fetch anomalies",
      );
      if (mounted) {
        setState(() {
          _isFetching = false;
          _hasAnomalies = false;
        });
      }
    }
  }

  void _navigateToReport() {
    if (_fetchedAnomalies != null && _fetchedAnomalies!.isNotEmpty) {
      // Navigate using a full screen push (not nested route)
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => AnomaliesReportScreen(
            anomalies: _fetchedAnomalies!,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _animationTimer?.cancel();
    _cubitSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              // Main content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Image.asset(
                      "assets/icons/logo.png",
                      height: 80.h,
                      width: 120.w,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 40.h),

                    // Car with magnifying glass animation
                    SizedBox(
                      height: 400.h,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Car image (placeholder)
                          Container(
                            width: 300.w,
                            height: 200.h,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.directions_car,
                                size: 120.sp,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ),

                          // Animated magnifying glass
                          AnimatedBuilder(
                            animation: _magnifierAnimation,
                            builder: (context, child) {
                              final offset = _magnifierAnimation.value;
                              return Transform.translate(
                                offset: Offset(
                                  offset.dx * 150.w,
                                  offset.dy * 100.h,
                                ),
                                child: child,
                              );
                            },
                            child: Icon(
                              Icons.search,
                              size: 80.sp,
                              color: ColorsManager.mainBlueColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 60.h),

                    // "C'est GRATUIT" text
                    Text(
                      "C'est GRATUIT",
                      style: GoogleFonts.poppins(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: ColorsManager.mainBlueColor,
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Button
                    _buildReportButton(),
                  ],
                ),
              ),

              // Background gradient overlay
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.blue.shade100.withValues(alpha: 0.3),
                          Colors.green.shade100.withValues(alpha: 0.3),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildReportButton() {
    final bool isEnabled = !_isFetching && _hasAnomalies;

    return AnimatedScale(
      scale: _shouldAnimateButton ? 1.0 : 1.0,
      duration: const Duration(milliseconds: 1000),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: _shouldAnimateButton ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.elasticOut,
        builder: (context, value, child) {
          final scale = 1.0 + (sin(value * pi * 2) * 0.1);
          return Transform.scale(
            scale: _shouldAnimateButton ? scale : 1.0,
            child: child,
          );
        },
        onEnd: () {
          if (mounted) {
            _animationCount++;
            if (_animationCount < 3) {
              // Stop current animation
              setState(() => _shouldAnimateButton = false);
              
              // Wait 1.5 seconds before next animation
              Future.delayed(const Duration(milliseconds: 1500), () {
                if (mounted) {
                  setState(() => _shouldAnimateButton = true);
                }
              });
            } else {
              // Stop after 3 animations
              setState(() => _shouldAnimateButton = false);
            }
          }
        },
        child: SizedBox(
          width: 250.w,
          height: 56.h,
          child: ElevatedButton(
            onPressed: isEnabled ? _navigateToReport : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isEnabled
                  ? ColorsManager.mainBlueColor
                  : Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r),
              ),
              elevation: isEnabled ? 8 : 0,
            ),
            child: _isFetching
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.w,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Flexible(
                        child: Text(
                          "Recherche d'anomalies...",
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : Text(
                    "Voir le rapport",
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: isEnabled ? Colors.white : Colors.grey.shade500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
