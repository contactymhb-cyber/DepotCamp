import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/dialogs/dialog_confirm_vehicle_status_update.dart';
import 'package:depotcamp_backoffice/ui/widgets/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StatusSection extends StatelessWidget {
  const StatusSection({super.key});

  Future<void> onUpdateVehicleStatus({
    required BuildContext context,
    required ClientState state,
    required VehicleStatus newStatus,
  }) async {
    if (state.selectedClient == null ||
        state.selectedClient!.vehicleStatus == newStatus) {
      return;
    }
    final cubit = context.read<ClientCubit>();
    final environment = context.read<Environment>();
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DialogConfirmVehicleStatusUpdate(
        currentStatus: state.selectedClient!.vehicleStatus.label,
        newStatus: newStatus.label,
        vehicleInfo: state.selectedClient!.vehiclePlate,
      ),
    );
    if (result == true) {
      await cubit.updateClient(
        environment: environment,
        vehicleStatus: newStatus.value,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'État',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        BlocBuilder<ClientCubit, ClientState>(
          builder: (context, state) {
            return Row(
              children: [
                StatusChip(
                  label: VehicleStatus.enVente.label,
                  color: const Color(0xFF4CAF50),
                  isSelected:
                      state.selectedClient?.vehicleStatus ==
                      VehicleStatus.enVente,
                  onTap: () async => onUpdateVehicleStatus(
                    context: context,
                    state: state,
                    newStatus: VehicleStatus.enVente,
                  ),
                ),
                const SizedBox(width: 12),
                StatusChip(
                  label: VehicleStatus.vendu.label,
                  color: const Color(0xFFFF5252),
                  isSelected:
                      state.selectedClient?.vehicleStatus ==
                      VehicleStatus.vendu,
                  onTap: () async => onUpdateVehicleStatus(
                    context: context,
                    state: state,
                    newStatus: VehicleStatus.vendu,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
