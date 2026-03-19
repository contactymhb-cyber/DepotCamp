import "dart:async";

import "package:dartz/dartz.dart";
import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/services/crashlytics_service.dart";
import "package:depotcamp/offers/domain/entities/offer.dart";
import "package:depotcamp/offers/domain/entities/params.dart";
import "package:depotcamp/offers/domain/usecases/accept_offer.dart";
import "package:depotcamp/offers/domain/usecases/get_active_offer.dart";
import "package:depotcamp/offers/domain/usecases/reject_offer.dart";
import "package:depotcamp/offers/presentation/state/cubit/offer_state.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";

class OfferCubit extends Cubit<OfferState> {
  final FirebaseAuth _firebaseAuth;
  final UseCaseGetActiveOffer _useCaseGetActiveOffer;
  final UseCaseAcceptOffer _useCaseAcceptOffer;
  final UseCaseRejectOffer _useCaseRejectOffer;
  final AnalyticsService _analyticsService;
  final CrashlyticsService _crashlyticsService;

  Timer? _countdownTimer;
  Offer? _currentOffer;

  OfferCubit({
    required FirebaseAuth firebaseAuth,
    required UseCaseGetActiveOffer useCaseGetActiveOffer,
    required UseCaseAcceptOffer useCaseAcceptOffer,
    required UseCaseRejectOffer useCaseRejectOffer,
    required AnalyticsService analyticsService,
    required CrashlyticsService crashlyticsService,
  })  : _firebaseAuth = firebaseAuth,
        _useCaseGetActiveOffer = useCaseGetActiveOffer,
        _useCaseAcceptOffer = useCaseAcceptOffer,
        _useCaseRejectOffer = useCaseRejectOffer,
        _analyticsService = analyticsService,
        _crashlyticsService = crashlyticsService,
        super(const OfferInitial());

  String? getCurrentUserId() => _firebaseAuth.currentUser?.uid;

  Future<void> loadActiveOffer() async {
    final String? uid = getCurrentUserId();
    if (uid == null) {
      emit(const OfferError(message: "Utilisateur non connecté"));
      return;
    }

    emit(const OfferLoading());

    try {
      final Either<String, Offer?> result = await _useCaseGetActiveOffer(
        ParamsGetActiveOffer(clientUid: uid),
      );

      result.fold(
        (String failure) {
          debugPrint("Load active offer failure: $failure");
          _crashlyticsService.logError(
            Exception(failure),
            StackTrace.current,
            reason: "Load active offer failed",
          );
          emit(OfferError(message: failure));
        },
        (Offer? offer) {
          if (offer == null) {
            emit(const OfferError(message: "Aucune offre active"));
            return;
          }

          _currentOffer = offer;

          // Check if offer has expired
          if (offer.expiresAt != null &&
              DateTime.now().isAfter(offer.expiresAt!)) {
            emit(const OfferExpired());
            _analyticsService.logOfferExpired(offer.offerId, offer.price);
            return;
          }

          // Calculate time remaining
          final Duration timeRemaining = offer.expiresAt != null
              ? offer.expiresAt!.difference(DateTime.now())
              : Duration.zero;

          emit(OfferLoaded(offer: offer, timeRemaining: timeRemaining));

          // Start countdown timer
          _startCountdownTimer();

          _analyticsService.logOfferViewed(offer.offerId, offer.price);
        },
      );
        } catch (e, st) {
      debugPrint("Error loading active offer: $e");
      _crashlyticsService.logError(
        e,
        st,
        reason: "Load active offer exception",
      );
      emit(OfferError(message: "Erreur inattendue: $e"));
    }
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_currentOffer?.expiresAt == null) return;

      final Duration timeRemaining =
          _currentOffer!.expiresAt!.difference(DateTime.now());

      if (timeRemaining.isNegative || timeRemaining.inSeconds <= 0) {
        _countdownTimer?.cancel();
        emit(const OfferExpired());
        _analyticsService.logOfferExpired(
          _currentOffer!.offerId,
          _currentOffer!.price,
        );
      } else if (state is OfferLoaded || state is OfferActionError) {
        emit(OfferLoaded(
          offer: _currentOffer!,
          timeRemaining: timeRemaining,
        ));
      }
    });
  }

  Future<void> acceptOffer(String offerId) async {
    final String? uid = getCurrentUserId();
    if (uid == null) {
      emit(const OfferError(message: "Utilisateur non connecté"));
      return;
    }

    emit(const OfferAccepting());

    try {
      final Either<String, String> result = await _useCaseAcceptOffer(
        ParamsAcceptOffer(clientUid: uid, offerId: offerId),
      );

      result.fold(
        (String failure) {
          debugPrint("Accept offer failure: $failure");
          _crashlyticsService.logError(
            Exception(failure),
            StackTrace.current,
            reason: "Accept offer failed",
          );
          final Duration timeRemaining = _currentOffer?.expiresAt != null
              ? _currentOffer!.expiresAt!.difference(DateTime.now())
              : Duration.zero;
          
          if (_currentOffer != null) {
            emit(OfferActionError(
              message: failure,
              offer: _currentOffer!,
              timeRemaining: timeRemaining,
            ));
          } else {
            emit(OfferError(message: failure));
            Future.delayed(const Duration(seconds: 2), loadActiveOffer);
          }
        },
        (String success) {
          _countdownTimer?.cancel();
          emit(OfferActionSuccess(message: success));
          _analyticsService.logOfferAccepted(
            offerId,
            _currentOffer?.price ?? 0,
          );
        },
      );
    } catch (e, st) {
      debugPrint("Error accepting offer: $e");
      _crashlyticsService.logError(
        e,
        st,
        reason: "Accept offer exception",
      );
      final Duration timeRemaining = _currentOffer?.expiresAt != null
          ? _currentOffer!.expiresAt!.difference(DateTime.now())
          : Duration.zero;
      
      if (_currentOffer != null) {
        emit(OfferActionError(
          message: "Erreur inattendue: $e",
          offer: _currentOffer!,
          timeRemaining: timeRemaining,
        ));
      } else {
        emit(OfferError(message: "Erreur inattendue: $e"));
        Future.delayed(const Duration(seconds: 2), loadActiveOffer);
      }
    }
  }

  Future<void> rejectOffer(String offerId) async {
    final String? uid = getCurrentUserId();
    if (uid == null) {
      emit(const OfferError(message: "Utilisateur non connecté"));
      return;
    }

    emit(const OfferRejecting());

    try {
      final Either<String, String> result = await _useCaseRejectOffer(
        ParamsRejectOffer(clientUid: uid, offerId: offerId),
      );

      result.fold(
        (String failure) {
          debugPrint("Reject offer failure: $failure");
          _crashlyticsService.logError(
            Exception(failure),
            StackTrace.current,
            reason: "Reject offer failed",
          );
          final Duration timeRemaining = _currentOffer?.expiresAt != null
              ? _currentOffer!.expiresAt!.difference(DateTime.now())
              : Duration.zero;

          if (_currentOffer != null) {
            emit(OfferActionError(
              message: failure,
              offer: _currentOffer!,
              timeRemaining: timeRemaining,
            ));
          } else {
            emit(OfferError(message: failure));
            Future.delayed(const Duration(seconds: 2), loadActiveOffer);
          }
        },
        (String success) {
          _countdownTimer?.cancel();
          emit(OfferActionSuccess(message: success));
          _analyticsService.logOfferRejected(
            offerId,
            _currentOffer?.price ?? 0,
          );
        },
      );
    } catch (e, st) {
      debugPrint("Error rejecting offer: $e");
      _crashlyticsService.logError(
        e,
        st,
        reason: "Reject offer exception",
      );
      final Duration timeRemaining = _currentOffer?.expiresAt != null
          ? _currentOffer!.expiresAt!.difference(DateTime.now())
          : Duration.zero;

      if (_currentOffer != null) {
        emit(OfferActionError(
          message: "Erreur inattendue: $e",
          offer: _currentOffer!,
          timeRemaining: timeRemaining,
        ));
      } else {
        emit(OfferError(message: "Erreur inattendue: $e"));
        Future.delayed(const Duration(seconds: 2), loadActiveOffer);
      }
    }
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    return super.close();
  }
}
