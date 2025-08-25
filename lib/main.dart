import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depotcamp/app/ui/screens/app_widget.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/login/ui/state/cubit/auth_cubit.dart';
import 'package:depotcamp/repository/repository.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'app/ui/environment.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final FirebaseApp firebaseApp = await Firebase.initializeApp(
    options: Environment.flavor.firebaseOptions,
    name: Environment.flavor.firebaseOptions.projectId,
  );
  // final FirebaseAnalytics analytics = FirebaseAnalytics.instanceFor(
  //   app: firebaseApp,
  // );
  final FirebaseCrashlytics crashlytics = FirebaseCrashlytics.instance;
  final FirebaseAuth firebaseAuth = FirebaseAuth.instanceFor(app: firebaseApp);
  final FirebaseFirestore firestore = FirebaseFirestore.instanceFor(
    app: firebaseApp,
  );
  final Dio dio = Dio()
    ..interceptors.add(
      PrettyDioLogger(
        enabled: true,
        responseHeader: true,
        error: true,
        request: true,
        requestBody: true,
        requestHeader: true,
        responseBody: true,
      ),
    );
  await firebaseApp.setAutomaticDataCollectionEnabled(true);
  // await analytics.setAnalyticsCollectionEnabled(true);
  await crashlytics.setCrashlyticsCollectionEnabled(true);
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FirebaseApp>(create: (_) => firebaseApp),
        RepositoryProvider<FirebaseCrashlytics>(create: (_) => crashlytics),
        RepositoryProvider<FirebaseAuth>(create: (context) => firebaseAuth),
        RepositoryProvider<FirebaseFirestore>(create: (context) => firestore),
        // RepositoryProvider<FirebaseAnalytics>(create: (_) => analytics),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthCubit(
              Repository(
                auth: context.read<FirebaseAuth>(),
                firestore: context.read<FirebaseFirestore>(),
                dio: dio,
              ),
            ),
          ),
          BlocProvider(
            create: (context) => HomeCubit(
              Repository(
                auth: context.read<FirebaseAuth>(),
                firestore: context.read<FirebaseFirestore>(),
                dio: dio,
              ),
            ),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      child: AppWidget(),
    );
  }
}
