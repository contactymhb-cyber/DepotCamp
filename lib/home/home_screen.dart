import 'package:depotcamp/app/ui/widgets/depot_camp_text_button.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _currentPrice = 39000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black, size: 28),
          onPressed: () {},
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                // ==== Logo ====
                Image.asset(
                  'assets/logo/logo_horizontal.png', // Replace with your actual logo asset

                  fit: BoxFit.contain,
                ),

                verticalSpace(10),

                // ==== Mon prix souhaité ====
                Text(
                  'Mon prix souhaité',
                  style: GoogleFonts.poppins(
                    fontSize: 30.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F4792), // dark blue
                  ),
                ),
                verticalSpace(10),
                Text(
                  '${_currentPrice.toStringAsFixed(0)},00€*',
                  style: GoogleFonts.poppins(
                    fontSize: 40.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F4792), // dark blue
                  ),
                ),
                verticalSpace(8),

                // Slider
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFF003366),
                      inactiveTrackColor: Colors.grey[300],
                      thumbColor: const Color(0xFF003366),
                      overlayColor: const Color(0x33003366),
                    ),
                    child: Slider(
                      value: _currentPrice,
                      min: 20000,
                      max: 50000,
                      divisions: 300,
                      onChanged: (value) {
                        setState(() {
                          _currentPrice = value;
                        });
                      },
                    ),
                  ),
                ),
                verticalSpace(10),
                // Actualiser button
                DepotCampTextButton(
                  buttonText: "ACTUALISER",
                  onPressed: () {},
                  borderRadius: 50.r,
                  buttonWidth: MediaQuery.of(context).size.width * 0.5,
                  buttonHeight: 50.h,
                ),

                verticalSpace(20),

                // Instruction text
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'A tout moment, utilisez ce curseur pour ajuster votre prix net vendeur si nécessaire.\n*prix net vendeur, vous revenant.',
                    textAlign: TextAlign.start,
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F4792),
                    ),
                  ),
                ),

                verticalSpace(20),

                // ==== Rachat immédiat box ====
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Rachat immédiat',
                        style: GoogleFonts.poppins(
                          fontSize: 30.sp,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F4792), // dark blue
                        ),
                      ),
                      verticalSpace(10),
                      Text(
                        '34,500€*',
                        style: GoogleFonts.poppins(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F4792),
                        ),
                      ),
                      verticalSpace(10),
                      DepotCampTextButton(
                        buttonText: "ACTUALISER",
                        onPressed: () {},
                        borderRadius: 50.r,
                        buttonWidth: MediaQuery.of(context).size.width * 0.5,
                        buttonHeight: 50.h,
                      ),
                    ],
                  ),
                ),

                verticalSpace(12),

                // Footer note
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    'Attention, votre paiement sera effectué en instantané dans les 24h sur votre compte bancaire.\n*prix net vendeur, vous revenant.',
                    textAlign: TextAlign.start,
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3BC142),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
