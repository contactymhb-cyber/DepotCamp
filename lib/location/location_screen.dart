import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LatLng depotCampLocation = LatLng(43.9125, 4.6906); // Example coords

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ==== Logo ====
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Image.asset('assets/icons/logo.png', fit: BoxFit.contain),
            ),

            verticalSpace(10),

            // ==== Title ====
            Text(
              'Où est mon véhicule ?',
              style: CustomTextStyles.font30MainBlueBold,
              textAlign: TextAlign.center,
            ),

            verticalSpace(10),

            // ==== Description ====
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                "Dans cette fonctionnalité, vous serez au courant en temps (quasi) réel de la localisation de votre véhicule. "
                "Une vidange, un passage au contrôle technique ?\n"
                "Nous mettons à jour automatiquement la situation géographique de votre véhicule !",
                style: CustomTextStyles.font16GreyRegular,
                textAlign: TextAlign.start,
              ),
            ),

            verticalSpace(15),

            // ==== Map ====
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.7),
                      blurRadius: 10.r,
                      offset: const Offset(0, -2), // shadow above the curve
                    ),
                  ],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10.r),
                    topRight: Radius.circular(10.r),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10.r),
                    topRight: Radius.circular(10.r),
                  ),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: depotCampLocation,
                      initialZoom: 13,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.depotcamp',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: depotCampLocation,
                            width: 120.w, // Just enough space for icon + text
                            height: 100.h, // Enough for both stacked vertically
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 40,
                                  color: ColorsManager.redColor,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      "DÉPÔT.CAMP",
                                      style:
                                          CustomTextStyles.font15MainBlueBold,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
