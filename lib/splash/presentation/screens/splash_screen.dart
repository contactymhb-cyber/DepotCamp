import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/router/app_router.gr.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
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

      // Delay for splash animation
      await Future.delayed(const Duration(seconds: 3));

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
            authenticated: () {
              context.router.pushAndPopUntil(
                const HomeRoute(),
                predicate: (_) => false,
              );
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
