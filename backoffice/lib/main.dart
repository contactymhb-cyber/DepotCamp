import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/admin_repository.dart';
import 'package:depotcamp_backoffice/repository/auth_repository.dart';
import 'package:depotcamp_backoffice/state/auth/auth_cubit.dart';
import 'package:depotcamp_backoffice/state/auth/auth_state.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/ui/authentication_screen.dart';
import 'package:depotcamp_backoffice/ui/client_management_screen.dart';
import 'package:depotcamp_backoffice/ui/widgets/notification_widget.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'notification_service.dart';

Future<void> app(Environment environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  final FirebaseApp firebaseApp = await Firebase.initializeApp(
    options: environment.firebaseOptions,
  );
  final FirebaseFirestore firestore = FirebaseFirestore.instanceFor(
    app: firebaseApp,
  );
  final FirebaseMessaging messaging = FirebaseMessaging.instance;
  final Dio dio = Dio()
    ..interceptors.addAll([
      PrettyDioLogger(
        enabled: true,
        responseHeader: true,
        error: true,
        request: true,
        requestBody: true,
        requestHeader: true,
        responseBody: true,
      ),
      // AuthorizationInterceptor(),

      // Response interceptor (handles auth errors)
      // ResponseInterceptor(
      //   onTokenExpired: () async => firebaseAuth.signOut(),
      //   onUnauthorized: () async => firebaseAuth.signOut(),
      //   onAdminRequired: () => showDialog(
      //     context: context,
      //     builder: (context) => DialogAdminRequired(),
      //   ),
      // ),
    ]);
  final NotificationService notificationService = NotificationService(
    environment: environment,
    dio: dio,
    messaging: messaging,
  );
  await notificationService.initialize(
    onMessage: (message) {
      NotificationHandler.showNotification(message);
    },
  );
  if (kIsWeb) {
    firestore.settings = const Settings(
      persistenceEnabled: false, // Disable for web
    );
  }
  final FirebaseAuth firebaseAuth = FirebaseAuth.instanceFor(app: firebaseApp);
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Environment>(create: (context) => environment),
        RepositoryProvider<Dio>(create: (context) => dio),
        RepositoryProvider<AuthRepository>(
          create: (context) =>
              AuthRepository(firebaseAuth: firebaseAuth, dio: context.read()),
        ),
        RepositoryProvider<ClientRepository>(
          create: (context) => ClientRepository(
            dio: context.read(),
            auth: firebaseAuth,
            firestore: firestore,
          ),
        ),
        RepositoryProvider<NotificationService>(
          create: (context) => notificationService,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthCubit(authRepository: context.read()),
          ),
          BlocProvider(
            create: (context) => ClientCubit(
              clientRepository: context.read(),
              authRepository: context.read(),
            ),
          ),
        ],
        child: const DepotCampApp(),
      ),
    ),
  );
}

class DepotCampApp extends StatelessWidget {
  const DepotCampApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Depot Camp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          return state.maybeWhen(
            authenticated: (user) => const ClientManagementScreen(),
            orElse: () => const AuthScreen(),
          );
        },
      ),
      navigatorObservers: [FlutterSmartDialog.observer],
      builder: FlutterSmartDialog.init(
        builder: (context, child) => Stack(
          children: [
            Positioned.fill(
              child: FittedBox(
                child: Image.asset("assets/images/background.jpg"),
              ),
            ),
            Positioned.fill(child: Center(child: child ?? const SizedBox())),
          ],
        ),
      ),
    );
  }
}
