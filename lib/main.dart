import 'package:depotcamp/user_profile/user_profile_screen.dart';
import 'package:depotcamp/vehicle_price/vehicle_price_screen.dart';
import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'home/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampingCar',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
