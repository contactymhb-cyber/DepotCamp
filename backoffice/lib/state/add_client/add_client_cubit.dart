import 'dart:math';

import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/admin_repository.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/ui/dialogs/dialog_select_vehicle_location.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'add_client_state.dart';

class AddClientCubit extends Cubit<AddClientState> {
  AddClientCubit({required ClientRepository clientRepository})
    : _clientRepository = clientRepository,
      super(AddClientState()) {
    generatePassword();
  }

  final ClientRepository _clientRepository;

  void generatePassword() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#%&*';
    final random = Random();
    final password = String.fromCharCodes(
      Iterable.generate(
        8,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
    emit(state.copyWith(password: password));
  }

  void updateVehicleStatus(VehicleStatus status) {
    emit(state.copyWith(vehicleStatus: status));
  }

  void setModeHivernage(bool value) {
    emit(state.copyWith(isModeHivernage: value));
  }

  void setModeChargeComplete(bool value) {
    emit(state.copyWith(isModeChargeComplete: value));
  }

  void setModeTestEtancheite(bool value) {
    emit(state.copyWith(isModeTestEtancheite: value));
  }

  Future<void> createClient({
    required Environment environment,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String vehicleBrand,
    required String vehicleModel,
    required String plate,
    required String? sellPrice,
    required String? offerPrice,
    required String? referralPlate1,
    required String? referralPlate2,
    required String? referralPlate3,
  }) async {
    if (state.vehicleLocation == null) {
      emit(
        state.copyWith(alertFailure: "Veuillez sélectionner une localisation"),
      );
      return;
    }
    emit(state.copyWith(isLoading: true));
    final result = await _clientRepository.createClient(
      environment: environment,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      password: state.password!,
      isModeHivernage: state.isModeHivernage,
      isModeChargeComplete: state.isModeChargeComplete,
      isModeTestEtancheite: state.isModeTestEtancheite,
      plate: plate,
      vehicleBrand: vehicleBrand,
      vehicleModel: vehicleModel,
      vehicleStatus: state.vehicleStatus.value,
      lat: state.vehicleLocation?.lat ?? 0.0,
      lng: state.vehicleLocation?.lng ?? 0.0,
      sellPrice: sellPrice,
      rachatImmediat: offerPrice,
      plate1: referralPlate1,
      plate2: referralPlate2,
      plate3: referralPlate3,
    );
    result.fold(
      (String failure) =>
          emit(state.copyWith(isLoading: false, alertFailure: failure)),
      (String success) => emit(
        state.copyWith(
          isLoading: false,
          isSubmitted: true,
          alertSuccess: success,
        ),
      ),
    );
  }

  void clearAlerts() =>
      emit(state.copyWith(alertFailure: null, alertSuccess: null));

  void setVehicleLocation(Location location) =>
      emit(state.copyWith(vehicleLocation: location));
}
