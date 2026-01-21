import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/ui/input_validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../state/client/client_cubit.dart';
import 'plate_field.dart';

class ReferralSection extends StatelessWidget {
  const ReferralSection({required this.client, super.key});

  final Client client;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(Icons.group_add_outlined, size: 20, color: Colors.black54),
            SizedBox(width: 8),
            Text(
              'Parrainage',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PlateField(
          label: 'Plaque n°1',
          value: client.referralPlate1 ?? 'XX-XX-XX',
          validator: InputValidators.validateVehiclePlateOptional,
          onUpdateField: (String value) async {
            await context.read<ClientCubit>().updateClient(
              environment: context.read(),
              referralPlate1: value,
            );
            return true;
          },
        ),
        const SizedBox(height: 12),
        PlateField(
          label: 'Plaque n°2',
          value: client.referralPlate2 ?? 'XX-XX-XX',
          validator: InputValidators.validateVehiclePlateOptional,
          onUpdateField: (String value) async {
            await context.read<ClientCubit>().updateClient(
              environment: context.read(),
              referralPlate2: value,
            );
            return true;
          },
        ),
        const SizedBox(height: 12),
        PlateField(
          label: 'Plaque n°3',
          value: client.referralPlate3 ?? 'XX-XX-XX',
          validator: InputValidators.validateVehiclePlateOptional,
          onUpdateField: (String value) async {
            await context.read<ClientCubit>().updateClient(
              environment: context.read(),
              referralPlate3: value,
            );
            return true;
          },
        ),
      ],
    );
  }
}
