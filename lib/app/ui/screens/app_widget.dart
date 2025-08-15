import 'package:flutter/material.dart';

import '../router/app_router.dart';
final AppRouter _appRouter = AppRouter();

class AppWidget extends StatelessWidget {
  const AppWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: "CampingCar",
    theme: ThemeData(),
    debugShowCheckedModeBanner: false,
    routerConfig: _appRouter.config(),
  );
}
