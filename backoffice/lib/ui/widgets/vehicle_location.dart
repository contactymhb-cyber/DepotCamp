import 'package:depotcamp_backoffice/ui/dialogs/dialog_select_vehicle_location.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VehicleLocation extends StatelessWidget {
  final String lat;
  final String lng;
  final ValueChanged<Location> onChangeLocation;

  const VehicleLocation({
    super.key,
    required this.lat,
    required this.lng,
    required this.onChangeLocation,
  });

  void _showSnackBarSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: 20,
          right: 20,
          left: MediaQuery.of(context).size.width > 600
              ? MediaQuery.of(context).size.width - 400
              : 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Localisation de la carte",
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Row(
            children: [
              Text("$lat, $lng", style: const TextStyle(fontSize: 14)),
              const Spacer(),
              IconButton(
                onPressed: () async {
                  _showSnackBarSuccess(
                    context,
                    "Emplacement du véhicule copié dans le presse-papiers !",
                  );
                  await Clipboard.setData(ClipboardData(text: "$lat, $lng"));
                },
                icon: Icon(Icons.copy),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () async => _onChangeVehicleLocation(
                  context: context,
                  initialLocation: lat.isEmpty || lng.isEmpty
                      ? null
                      : Location(
                          lat: num.tryParse(lat)?.toDouble() ?? 0.0,
                          lng: num.tryParse(lng)?.toDouble() ?? 0.0,
                        ),
                ),
                icon: Icon(Icons.edit_location_alt_outlined),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _onChangeVehicleLocation({
    required BuildContext context,
    Location? initialLocation,
  }) async {
    final Location? location = await DialogSelectVehicleLocation.show(
      context,
      initialLocation: initialLocation ?? Location(lat: 43.94854525350725, lng: 4.692372737406122),
    );

    if (location != null) {
      debugPrint('SelectedVehicleLocation: ${location.lat}, ${location.lng}');
      onChangeLocation(location);
    }
  }
}
