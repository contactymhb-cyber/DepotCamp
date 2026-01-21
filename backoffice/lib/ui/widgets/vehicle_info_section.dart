import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/ui/dialogs/dialog_select_vehicle_location.dart';
import 'package:depotcamp_backoffice/ui/input_validators.dart';
import 'package:depotcamp_backoffice/ui/widgets/info_row_editable.dart';
import 'package:depotcamp_backoffice/ui/widgets/vehicle_location.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VehicleInfoSection extends StatelessWidget {
  const VehicleInfoSection({required this.client, super.key});

  final Client client;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoRowEditable(
          label: 'Marque véhicule',
          value: client.vehicleBrand,
          validator: InputValidators.validateVehicleBrand,
          onUpdateField: (String value) async {
            await context.read<ClientCubit>().updateClient(
              environment: context.read(),
              vehicleBrand: value,
            );
            return true;
          },
        ),
        const SizedBox(height: 12),
        InfoRowEditable(
          label: 'Modèle',
          value: client.vehicleModel,
          validator: InputValidators.validateVehicleModel,
          onUpdateField: (String value) async {
            await context.read<ClientCubit>().updateClient(
              environment: context.read(),
              vehicleModel: value,
            );
            return true;
          },
        ),
        const SizedBox(height: 12),
        InfoRowEditable(
          label: 'Immatriculation',
          value: client.vehiclePlate,
          validator: InputValidators.validateVehiclePlateFrance,
          onUpdateField: (String value) async {
            await context.read<ClientCubit>().updateClient(
              environment: context.read(),
              vehiclePlate: value,
            );
            return true;
          },
        ),
        const SizedBox(height: 12),
        VehicleLocation(
          lat: client.vehicleLocationLat,
          lng: client.vehicleLocationLng,
          onChangeLocation: (Location newLocation) async =>
              context.read<ClientCubit>().updateClientVehicleLocation(
                location: newLocation,
                environment: context.read(),
              ),
        ),
      ],
    );
  }
}
