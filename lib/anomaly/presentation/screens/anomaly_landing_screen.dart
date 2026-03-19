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
    _magnifierAnimation =
        Tween<Offset>(begin: Offset.zero, end: _getRandomPosition()).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );

    // Start animation loop
    _startAnimationLoop();

    // Start fetching anomalies
    _fetchAnomalies();

    // Log screen view
    getIt<AnalyticsService>().logScreenView(
      screenName: "Anomaly Landing Screen",
    );
  }

  void _startAnimationLoop() {
    _animationController.forward().then((_) {
      if (_isFetching && mounted) {
        // Generate new random position
        setState(() {
          _magnifierAnimation =
              Tween<Offset>(
                begin: _magnifierAnimation.value,
                end: _getRandomPosition(),
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Curves.easeInOut,
                ),
              );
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
      _magnifierAnimation =
          Tween<Offset>(
            begin: _magnifierAnimation.value,
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeInOut,
            ),
          );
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
      _cubitSubscription = context.read<AnomalyCubit>().stream.listen((
        AnomalyState state,
      ) {
        state.maybeWhen(
          loaded: (List<Anomaly> anomalies, int unreadCount) {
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
          error: (String message) {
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
      Navigator.of(context)
          .push(
            MaterialPageRoute<void>(
              builder: (BuildContext context) =>
                  AnomaliesReportScreen(anomalies: _fetchedAnomalies!),
            ),
          )
          .then((_) {
            // When returning from report screen, re-fetch anomalies
            if (mounted) {
              setState(() {
                _isFetching = true;
                _hasAnomalies = false;
                _fetchedAnomalies = null;
                _shouldAnimateButton = false;
                _animationCount = 0;
              });

              // Reset and restart magnifier animation
              _magnifierAnimation =
                  Tween<Offset>(
                    begin: Offset.zero,
                    end: _getRandomPosition(),
                  ).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Curves.easeInOut,
                    ),
                  );
              _animationController.reset();
              _startAnimationLoop();

              // Re-fetch anomalies
              _fetchAnomalies();
            }
          });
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
    body: Stack(
      children: <Widget>[
        // Background image
        Positioned.fill(
          child: Image.asset(
            "assets/icons/anomalies_background.png",
            fit: BoxFit.cover,
          ),
        ),

        // Main content
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Logo
              Image.asset(
                "assets/icons/logo-nobg.png",
                width: 200.w,
                height: 150.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 60.h),

              // Car with magnifying glass animation
              SizedBox(
                height: 400.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    // Animated magnifying glass
                    AnimatedBuilder(
                      animation: _magnifierAnimation,
                      builder: (BuildContext context, Widget? child) {
                        final Offset offset = _magnifierAnimation.value;
                        return Transform.translate(
                          offset: Offset(offset.dx * 150.w, offset.dy * 100.h),
                          child: child,
                        );
                      },
                      child: Image.asset(
                        "assets/icons/search_magnifier.png",
                        width: 200.w,
                        height: 200.w,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 60.h),
              Text(
                "Un rapide test ?",
                style: GoogleFonts.oswald(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  shadows: const <Shadow>[
                    Shadow(
                      color: ColorsManager.mainBlueColor,
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),

              Text(
                "On passe à l’atelier !",
                style: GoogleFonts.poppins(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -1.5,
                  shadows: <Shadow>[
                    const Shadow(
                      color: ColorsManager.mainBlueColor,
                      blurRadius: 10,
                      offset: Offset(0, 2),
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
      ],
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
        builder: (BuildContext context, double value, Widget? child) {
          final double scale = 1.0 + (sin(value * pi * 2) * 0.1);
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
          height: 38.h,
          child: ElevatedButton(
            onPressed: isEnabled ? _navigateToReport : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50.r),
              ),
            ),
            child: _isFetching
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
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
                            color: const Color(0xFF7FA859),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : Text(
                    _hasAnomalies
                        ? "Voir le rapport"
                        : "Aucune anomalie trouvée",
                    style: GoogleFonts.oswald(
                      fontSize: 18.sp,
                      // fontFamily: "ArialRounded",
                      fontWeight: FontWeight.w600,
                      color: isEnabled
                          ? const Color(0xFF7FA859)
                          : Colors.grey.shade500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
