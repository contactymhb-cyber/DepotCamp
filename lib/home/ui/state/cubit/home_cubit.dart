import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:depotcamp/app/repository/repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(HomeState());

  final Repository _repository;
  StreamSubscription? _clientSubscription;

  @override
  Future<void> close() {
    _clientSubscription?.cancel();
    return super.close();
  }

  void loadClient() {
    emit(state.copyWith(loading: true));

    final uid = getCurrentUserId();
    if (uid == null) {
      emit(state.copyWith(alertFailure: "Utilisateur non connecté"));
      return;
    }

    // Cancel any existing subscription
    _clientSubscription?.cancel();

    // Listen to the client stream
    _clientSubscription = _repository
        .watchClient(uid)
        .listen(
          (client) {
            if (client != null) {
              emit(state.copyWith(client: client, loading: false));
            } else {
              emit(
                state.copyWith(
                  alertFailure: "Client introuvable",
                  loading: false,
                ),
              );
            }
          },
          onError: (error) {
            emit(
              state.copyWith(alertFailure: error.toString(), loading: false),
            );
          },
        );
  }

  String? getCurrentUserId() => _repository.getCurrentUser()?.uid;

  /// -----------------------
  /// 🔄 NEW METHODS
  /// -----------------------

  Future<void> updateSellPrice(double newPrice) async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingSellPrice: true));

    final result = await _repository.updateSellPrice(
      uid: uid,
      newPrice: newPrice,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(alertFailure: failure, updatingSellPrice: false)),
      (success) =>
          emit(state.copyWith(alertSuccess: success, updatingSellPrice: false)),
    );
  }

  Future<void> acceptImmediateSell() async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(acceptingImmediateSell: true));

    final Either<String, String> result = await _repository.acceptImmediateSell(
      uid,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(alertFailure: failure, acceptingImmediateSell: false),
      ),
      (success) => emit(
        state.copyWith(alertSuccess: success, acceptingImmediateSell: false),
      ),
    );
  }

  Future<void> setMode({
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
  }) async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingMode: true));

    final Either<String, String> result = await _repository.setMode(
      uid: uid,
      isModeHivernage: isModeHivernage,
      isModeChargeComplete: isModeChargeComplete,
      isModeTestEtancheite: isModeTestEtancheite,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(alertFailure: failure, updatingMode: false)),
      (success) =>
          emit(state.copyWith(alertSuccess: success, updatingMode: false)),
    );
  }

  void clearAlerts() =>
      emit(state.copyWith(alertFailure: null, alertSuccess: null));

  Future<void> updateReferralPlates(List<String> referrals) async {
    final uid = getCurrentUserId();
    if (uid == null) return;
    emit(state.copyWith(updatingReferrals: true));
    final result = await _repository.updateReferrals(
      uid: uid,
      referrals: referrals,
    );
    result.fold(
      (String failure) =>
          emit(state.copyWith(alertFailure: failure, updatingReferrals: false)),
      (String success) =>
          emit(state.copyWith(alertSuccess: success, updatingReferrals: false)),
    );
  }
}
