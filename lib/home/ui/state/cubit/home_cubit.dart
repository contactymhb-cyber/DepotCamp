import 'dart:async';

import 'package:depotcamp/repository/repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_state.dart';
part 'home_cubit.freezed.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(HomeState.initial());

  final Repository _repository;
  StreamSubscription? _clientSubscription;

  @override
  Future<void> close() {
    _clientSubscription?.cancel();
    return super.close();
  }

  void loadClient() {
    emit(const HomeState.loading());

    final uid = getCurrentUserId();
    if (uid == null) {
      emit(const HomeState.error("Utilisateur non connecté"));
      return;
    }

    // Cancel any existing subscription
    _clientSubscription?.cancel();
    
    // Listen to the client stream
    _clientSubscription = _repository.watchClient(uid).listen((client) {
      if (client != null) {
        emit(
          HomeState.loaded(
            offerPrice: client.offerPrice,
            sellPrice: client.sellPrice,
          ),
        );
      } else {
        emit(const HomeState.error("Client introuvable"));
      }
    }, onError: (error) {
      emit(HomeState.error(error.toString()));
    });
  }

  String? getCurrentUserId() => _repository.getCurrentUser()?.uid;
}