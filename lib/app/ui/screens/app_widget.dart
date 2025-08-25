import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../router/app_router.dart';

final AppRouter _appRouter = AppRouter();

class AppWidget extends StatelessWidget {
  const AppWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(430, 932),
    minTextAdapt: true,
    splitScreenMode: true,
    child: MaterialApp.router(
      title: "CampingCar",
      theme: ThemeData(),
      debugShowCheckedModeBanner: false,
      routerConfig: _appRouter.config(),
    ),
  );
}
