import "package:depotcamp/offers/domain/entities/offer.dart";
import "package:equatable/equatable.dart";

abstract class OfferState extends Equatable {
  const OfferState();

  @override
  List<Object?> get props => <Object?>[];
}

class OfferInitial extends OfferState {
  const OfferInitial();
}

class OfferLoading extends OfferState {
  const OfferLoading();
}

class OfferLoaded extends OfferState {
  final Offer offer;
  final Duration timeRemaining;

  const OfferLoaded({
    required this.offer,
    required this.timeRemaining,
  });

  @override
  List<Object?> get props => <Object?>[offer, timeRemaining];
}

class OfferAccepting extends OfferState {
  const OfferAccepting();
}

class OfferRejecting extends OfferState {
  const OfferRejecting();
}

class OfferActionSuccess extends OfferState {
  final String message;

  const OfferActionSuccess({required this.message});

  @override
  List<Object?> get props => <Object?>[message];
}

class OfferActionError extends OfferState {
  final String message;
  final Offer offer;
  final Duration timeRemaining;

  const OfferActionError({
    required this.message,
    required this.offer,
    required this.timeRemaining,
  });

  @override
  List<Object?> get props => <Object?>[message, offer, timeRemaining];
}

class OfferError extends OfferState {
  final String message;

  const OfferError({required this.message});

  @override
  List<Object?> get props => <Object?>[message];
}

class OfferExpired extends OfferState {
  const OfferExpired();
}
