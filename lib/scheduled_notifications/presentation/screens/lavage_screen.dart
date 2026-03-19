import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/notification_service.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class LavageScreen extends StatefulWidget {
  final String? notificationId;
  final String? clientUid;

  const LavageScreen({
    super.key,
    this.notificationId,
    this.clientUid,
  });

  @override
  State<LavageScreen> createState() => _LavageScreenState();
}

class _LavageScreenState extends State<LavageScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _soapHorizontalAnimation;
  late Animation<double> _soapVerticalAnimation;
  late Animation<double> _soapRotationAnimation;
  late Animation<double> _foamSlideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    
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

  void _initializeAnimations() {
    // Main animation controller - 5 seconds, infinite loop
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    // Soap horizontal movement (left to right, with curves)
    _soapHorizontalAnimation = TweenSequence<double>(
      <TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: -0.3, end: 0.5)
              .chain(CurveTween(curve: Curves.easeInOutSine)),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.5, end: 1.2)
              .chain(CurveTween(curve: Curves.easeInOutSine)),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1.2, end: 0.3)
              .chain(CurveTween(curve: Curves.easeInOutSine)),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.3, end: -0.3)
              .chain(CurveTween(curve: Curves.easeInOutSine)),
          weight: 25,
        ),
      ],
    ).animate(_animationController);

    // Soap vertical movement (circular/wave pattern)
    _soapVerticalAnimation = TweenSequence<double>(
      <TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.3, end: 0.45)
              .chain(CurveTween(curve: Curves.easeInOutCubic)),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.45, end: 0.55)
              .chain(CurveTween(curve: Curves.easeInOutCubic)),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.55, end: 0.4)
              .chain(CurveTween(curve: Curves.easeInOutCubic)),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.4, end: 0.3)
              .chain(CurveTween(curve: Curves.easeInOutCubic)),
          weight: 25,
        ),
      ],
    ).animate(_animationController);

    // Soap rotation (adds dynamic feel)
    _soapRotationAnimation = Tween<double>(
      begin: -0.1,
      end: 0.1,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutSine,
      ),
    );

    // Foam slide animation (25% visible -> 100% -> 25%)
    _foamSlideAnimation = TweenSequence<double>(
      <TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.75, end: 0.0)
              .chain(CurveTween(curve: Curves.easeInOutQuad)),
          weight: 40,
        ),
        TweenSequenceItem<double>(
          tween: ConstantTween<double>(0.0),
          weight: 20,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.0, end: 0.75)
              .chain(CurveTween(curve: Curves.easeInOutQuad)),
          weight: 40,
        ),
      ],
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Background image
          Container(
          width: double.infinity,
          height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/icons/background-lavage-no-foam.png"),
                fit: BoxFit.fill,
              ),
            ),
          ),

          // Animated foam overlay
          AnimatedBuilder(
            animation: _foamSlideAnimation,
            builder: (BuildContext context, Widget? child) => Positioned(
              left: 0,
              right: 0,
              top: -100*_foamSlideAnimation.value,
              child: Image.asset(
                "assets/icons/foam.png",
                width: screenWidth,
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: <Widget>[
                SizedBox(height: 30.h),

                // Logo
                Image.asset(
                  "assets/icons/logo-nobg.png",
                  height: 150.h,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: 20.h),

                // Title
                Text(
                  "À la douche !",
                  style: TextStyle(
                    fontSize: 45.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                const Spacer(),

                // Body text
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    "Votre véhicule nécessite un bon lavage !",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontFamily: "ArialRounded",
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withAlpha(50),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 16),

                // Retour button
                SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () {
                      context.router.pushAndPopUntil(
                        AppHostRoute(),
                        predicate: (_) => false,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.black54, width: 2.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 60.w,
                        vertical: 4.h,
                      ),
                    ),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontFamily: "ArialRounded",
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF6C243B),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // Animated soap moving across screen
          AnimatedBuilder(
            animation: _animationController,
            builder: (BuildContext context, Widget? child) {
              final double soapWidth = 128;
              final double soapHeight = soapWidth * 0.8; // Maintain aspect ratio
              final double horizontalOffset =
                  screenWidth*.75 * _soapHorizontalAnimation.value;
              final double verticalOffset =
                  screenHeight *1.5 * _soapVerticalAnimation.value;

              return Positioned(
                left: horizontalOffset,
                top: verticalOffset - (soapHeight * 0.75), // 75% above screen
                child: Transform.rotate(
                  angle: _soapRotationAnimation.value,
                  child: Image.asset(
                    "assets/icons/soap.png",
                    width: soapWidth,
                    fit: BoxFit.contain,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
