import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/home/ui/state/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

@RoutePage()
class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ==== Logo ====
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Image.asset(
                    'assets/icons/logo.png',
                    fit: BoxFit.contain,
                    height: 150.h,
                  ),
                ),

                verticalSpace(10),

                // ==== Title ====
                Text(
                  'Où est mon véhicule ?',
                  style: CustomTextStyles.font28MainBlueBold,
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
                    style: CustomTextStyles.font14GreyRegular.copyWith(
                      fontSize: 15.sp,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),

                verticalSpace(15),

                // ==== Map ====
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (state.client == null) {
                        return Text("Aucun client trouvé");
                      }
                      final lat =
                          num.tryParse(
                            state.client!.vehicleLocationLat.toString(),
                          )?.toDouble() ??
                          0.0;
                      final lng =
                          num.tryParse(
                            state.client!.vehicleLocationLng.toString(),
                          )?.toDouble() ??
                          0.0;
                      final LatLng depotCampLocation = LatLng(
                        lat,
                        lng,
                      ); // Example coords
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.7),
                              blurRadius: 10.r,
                              offset: const Offset(
                                0,
                                -2,
                              ), // shadow above the curve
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
                                userAgentPackageName: 'com.depotcamp',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: depotCampLocation,
                                    width: 120.w,
                                    // Just enough space for icon + text
                                    height: 100.h,
                                    // Enough for both stacked vertically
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
                                              style: CustomTextStyles
                                                  .font14MainBlueBold,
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
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
