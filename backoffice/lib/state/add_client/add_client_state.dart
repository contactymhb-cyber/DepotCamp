import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/ui/dialogs/dialog_select_vehicle_location.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_client_state.freezed.dart';

@freezed
abstract class AddClientState with _$AddClientState {
  const AddClientState._();

  const factory AddClientState({
    @Default(null) String? password,
    @Default(VehicleStatus.enVente) VehicleStatus vehicleStatus,
    @Default(false) bool isModeHivernage,
    @Default(false) bool isModeChargeComplete,
    @Default(false) bool isModeTestEtancheite,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitted,
    @Default(null) String? alertFailure,
    @Default(null) String? alertSuccess,
    @Default(null) Location? vehicleLocation,
  }) = _AddClientState;
}
