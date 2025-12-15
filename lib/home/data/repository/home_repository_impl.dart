import "package:dartz/dartz.dart";
import "package:depotcamp/app/data/models/notification_model.dart";
import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/home/data/datasource/home_source_api.dart";
import "package:depotcamp/home/data/datasource/home_source_firestore.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";
import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/repository/home_repository.dart";
import "package:flutter/foundation.dart";

class HomeRepositoryImpl implements HomeRepository {
  final HomeSourceFirestore _sourceFirestore;
  final HomeSourceApi _sourceApi;

  HomeRepositoryImpl({
    required HomeSourceFirestore sourceFirestore,
    required HomeSourceApi sourceApi,
  }) : _sourceFirestore = sourceFirestore,
       _sourceApi = sourceApi;

  @override
  Stream<Client?> watchClient(String uid) => _sourceFirestore.watchClient(uid);

  @override
  Stream<List<ChatMessage>> watchMessages(String clientUid) => _sourceFirestore.watchMessages(clientUid);

  @override
  Stream<ChatMetadata?> getChatMetadata(String clientUid) => _sourceFirestore.getChatMetadata(clientUid);

  @override
  Stream<List<NotificationEntity>> watchNotifications({
    required String clientUid,
    required String clientEmail,
    String? vehicleStatus,
  }) => _sourceFirestore.watchNotifications(
    clientUid: clientUid,
    clientEmail: clientEmail,
    vehicleStatus: vehicleStatus,
  );

  @override
  Future<Either<Failure, String>> markChatAsReadByClient(
    String clientUid,
  ) async {
    try {
      final String message = await _sourceApi.markChatAsReadByClient(clientUid);
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, void>> sendMessage({
    required String message,
    required bool isSenderClient,
    required String clientUid,
    required String senderUid,
    String? type,
    String? attachmentUrl,
    String? attachmentFileName,
    int? attachmentFileSize,
    String? thumbnailUrl,
  }) async {
    try {
      await _sourceApi.sendMessage(
        message: message,
        isSenderClient: isSenderClient,
        clientUid: clientUid,
        senderUid: senderUid,
        type: type,
        attachmentUrl: attachmentUrl,
        attachmentFileName: attachmentFileName,
        attachmentFileSize: attachmentFileSize,
        thumbnailUrl: thumbnailUrl,
      );
      return const Right(null);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> setMode({
    required String uid,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
  }) async {
    try {
      final String message = await _sourceApi.setMode(
        uid: uid,
        isModeHivernage: isModeHivernage,
        isModeChargeComplete: isModeChargeComplete,
        isModeTestEtancheite: isModeTestEtancheite,
        lockNonScheduledVisitors: lockNonScheduledVisitors,
      );
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> updateReferrals({
    required String uid,
    required List<String> referrals,
  }) async {
    try {
      final String message = await _sourceApi.updateReferrals(
        uid: uid,
        referrals: referrals,
      );
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> updateSellPrice({
    required String uid,
    required double newPrice,
  }) async {
    try {
      final String message = await _sourceApi.updateSellPrice(
        uid: uid,
        newPrice: newPrice,
      );
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> acceptImmediateSell(String uid) async {
    try {
      final String message = await _sourceApi.acceptImmediateSell(uid);
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, List<NotificationEntity>>> getClientNotifications({
    required String uid,
  }) async {
    try {
      final List<NotificationModel> notifications = await _sourceApi.getClientNotifications(uid: uid);
      return Right(notifications);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, String>> markNotificationReadByClient({
    required String notificationId,
    required String clientUid,
  }) async {
    try {
      final String message = await _sourceApi.markNotificationReadByClient(
        notificationId: notificationId,
        clientUid: clientUid,
      );
      return Right(message);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Stream<PriceGauge?> watchPriceGauge() {
    try {
      return _sourceFirestore.watchPriceGauge();
    } catch (e) {
      debugPrint("Error watching price gauge: $e");
      return Stream.value(null);
    }
  }

  @override
  Future<Either<Failure, String>> boostSellPrice(String uid) async {
    try {
      final String result = await _sourceApi.boostSellPrice(uid);
      return Right(result);
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }
}
