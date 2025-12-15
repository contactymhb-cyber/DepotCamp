import "package:dartz/dartz.dart";
import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/core/domain/entities/failures.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:depotcamp/home/domain/entities/chat_metadata.dart";
import "package:depotcamp/home/domain/entities/price_gauge.dart";

abstract class HomeRepository {
  Stream<Client?> watchClient(String uid);

  Stream<List<ChatMessage>> watchMessages(String clientUid);

  Stream<ChatMetadata?> getChatMetadata(String clientUid);

  Stream<List<NotificationEntity>> watchNotifications({
    required String clientUid,
    required String clientEmail,
    String? vehicleStatus,
  });

  Future<Either<Failure, String>> markChatAsReadByClient(String clientUid);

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
  });

  Future<Either<Failure, String>> setMode({
    required String uid,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
  });

  Future<Either<Failure, String>> updateReferrals({
    required String uid,
    required List<String> referrals,
  });

  Future<Either<Failure, String>> updateSellPrice({
    required String uid,
    required double newPrice,
  });

  Future<Either<Failure, String>> acceptImmediateSell(String uid);

  Future<Either<Failure, List<NotificationEntity>>> getClientNotifications({
    required String uid,
  });

  Future<Either<Failure, String>> markNotificationReadByClient({
    required String notificationId,
    required String clientUid,
  });

  Stream<PriceGauge?> watchPriceGauge();

  Future<Either<Failure, String>> boostSellPrice(String uid);
}
