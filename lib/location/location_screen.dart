import 'package:auto_route/annotations.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/home/ui/state/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

@RoutePage()
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  GoogleMapController? _mapController;
  bool _locationPermissionGranted = false;
  LatLng? _userLocation;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    final status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      setState(() => _locationPermissionGranted = true);
      _getUserLocation();
    } else if (status.isDenied || status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permission de localisation refusée')),
      );
    }
  }

  Future<void> _getUserLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
        // Do NOT animate the map to user location
      });
    } catch (e) {
      debugPrint("Erreur localisation: $e");
    }
  }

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
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Image.asset(
                    'assets/icons/logo.png',
                    fit: BoxFit.contain,
                    height: 150.h,
                  ),
                ),
                verticalSpace(10),
                Text(
                  'Où est mon véhicule ?',
                  style: CustomTextStyles.font28MainBlueBold,
                  textAlign: TextAlign.center,
                ),
                verticalSpace(10),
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
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (state.client == null) {
                        return const Center(child: Text("Aucun client trouvé"));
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
                      final LatLng depotCampLocation = LatLng(lat, lng);

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.7),
                              blurRadius: 10.r,
                              offset: const Offset(0, -2),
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
                          child: GoogleMap(
                            onMapCreated: (controller) {
                              _mapController = controller;
                              // No camera animation to user location
                            },
                            initialCameraPosition: CameraPosition(
                              target: depotCampLocation,
                              zoom: 13,
                            ),
                            markers: {
                              Marker(
                                markerId: const MarkerId('depotCampMarker'),
                                position: depotCampLocation,
                                infoWindow: const InfoWindow(
                                  title: 'DÉPÔT.CAMP',
                                ),
                                icon: BitmapDescriptor.defaultMarkerWithHue(
                                  BitmapDescriptor.hueRed,
                                ),
                              ),
                            },
                            myLocationEnabled: false,
                            myLocationButtonEnabled: false,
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
