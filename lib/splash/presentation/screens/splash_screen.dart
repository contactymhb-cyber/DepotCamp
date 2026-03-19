import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/app/presentation/state/app_config_cubit.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:depotcamp/offers/domain/entities/offer.dart";
import "package:depotcamp/offers/domain/entities/params.dart";
import "package:depotcamp/offers/domain/usecases/get_active_offer.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Run after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final AuthCubit authCubit = context.read<AuthCubit>();
      final AppConfigCubit appConfigCubit = context.read<AppConfigCubit>();

      // Load app config (fetch drawer image URL) concurrently with the splash delay
      await Future.wait<void>(<Future<void>>[
        Future<void>.delayed(const Duration(seconds: 3)),
        appConfigCubit.loadAppConfig(),
      ]);

      // Check authentication
      authCubit.checkAuth();
    });
  }


  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Colors.white,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (BuildContext context, AuthState state) {
          state.whenOrNull(
            authenticated: () async {
              // Check for active offer before navigating to home
              final String? userId =
                  getIt<FirebaseAuth>().currentUser?.uid;

              if (userId != null) {
                try {
                  final result = await getIt<UseCaseGetActiveOffer>()(
                    ParamsGetActiveOffer(clientUid: userId),
                  );

                  result.fold(
                    (String failure) {
                      // No active offer or error, continue to home
                      if (mounted) {
                        context.router.pushAndPopUntil(
                          const HomeRoute(),
                          predicate: (_) => false,
                        );
                      }
                    },
                    (Offer? offer) {
                      if (offer != null && mounted) {
                        // Active offer exists, navigate to offer screen
                        context.router.pushAndPopUntil(
                           OfferRoute(),
                          predicate: (_) => false,
                        );
                      } else if (mounted) {
                        // No active offer, continue to home
                        context.router.pushAndPopUntil(
                          const HomeRoute(),
                          predicate: (_) => false,
                        );
                      }
                    },
                  );
                } catch (e) {
                  // Error checking offers, continue to home
                  if (mounted) {
                    context.router.pushAndPopUntil(
                      const HomeRoute(),
                      predicate: (_) => false,
                    );
                  }
                }
              } else {
                // No user, navigate to home anyway (shouldn't happen)
                if (mounted) {
                  context.router.pushAndPopUntil(
                    const HomeRoute(),
                    predicate: (_) => false,
                  );
                }
              }
            },
            unauthenticated: () {
              context.router.pushAndPopUntil(
                const LoginRoute(),
                predicate: (_) => false,
              );
            },
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Center(child: Image.asset("assets/icons/logo.png", height: 100.h)),
          ],
        ),
      ),
    );
}
