import 'package:firebase_core/firebase_core.dart';

enum Environment { dev, prod }

extension EnvironmentExtensions on Environment {
  FirebaseOptions get firebaseOptions => switch (this) {
    Environment.dev => const FirebaseOptions(
      apiKey: "AIzaSyA2BnJqHuCrv4Il3VqPi0WmNesdQRWuXsE",
      appId: "1:822593962911:web:38c65ca43ee0a354c1b3aa",
      messagingSenderId: "822593962911",
      projectId: "depot-camp---dev",
      measurementId: "G-PSFK32JBP7",
      storageBucket: "depot-camp---dev.firebasestorage.app",
      authDomain: "depot-camp---dev.firebaseapp.com",
    ),
    Environment.prod => const FirebaseOptions(
      apiKey: "AIzaSyBDPQdbskttEh6rTBftHagbVNsnd6QEBnM",
      appId: "1:479050043463:web:800c98124fb2a04d2de162",
      messagingSenderId: "479050043463",
      projectId: "depotcamp-prod",
      measurementId: "G-BSZZNS0XCK",
      storageBucket: "depotcamp-prod.firebasestorage.app",
      authDomain: "depotcamp-prod.firebaseapp.com",
    ),
  };

  String get _baseUrl => switch (this) {
    Environment.dev =>
      'https://us-central1-depot-camp---dev.cloudfunctions.net',
    Environment.prod => 'https://us-central1-depotcamp-prod.cloudfunctions.net',
  };

  String get vapidKey => switch (this) {
    Environment.dev =>
      'BH_Puao_YvG0fsVan99jMZtLMTB-utQg0Y0QdUKXzyGfvilWO7j2KWzDl_LMVIW6wgUNA8DAuLchY1vj4DtKQ6w',
    Environment.prod =>
      'BDDNQVUiYU2DWoN4QUS9zo5BoRwVBX2PhFP5V1Ed_o0UUW2OH7iBtmzAlM15SkaP0YZBrX2092YlwPBOc4rxE_A',
  };

  String get apiVerifyAdmin => '$_baseUrl/verifyAdmin';

  String get apiSaveFCMToken => '$_baseUrl/saveFCMToken';

  String get apiChangePassword => '$_baseUrl/changePassword';

  String get apiMarkChatAsReadBySupport => '$_baseUrl/markChatAsReadBySupport';

  String get apiSendMessage => '$_baseUrl/sendMessage';

  String get apiResetPassword => '$_baseUrl/resetPassword';

  String get apiGetAllClients => '$_baseUrl/getAllClients';

  String get apiGetAllNotifications => '$_baseUrl/getAllNotifications';

  String get apiCreateClient => '$_baseUrl/createClient';

  String get apiUpdateClient => '$_baseUrl/updateClient';

  String get apiDeleteClient => '$_baseUrl/deleteClient';

  String get apiNotifyClient => '$_baseUrl/notifyClient';

  String get apiNotifyGroup => '$_baseUrl/notifyGroup';

  String get apiUpdateVehicleLocation => '$_baseUrl/updateVehicleLocation';

  String get apiUpdateImmediateSellOffer =>
      '$_baseUrl/updateImmediateSellOffer';

  String get apiUpdatePriceGauge => '$_baseUrl/updatePriceGauge';

  // Anomaly APIs
  String get apiGetClientAnomalies => '$_baseUrl/getClientAnomalies';

  String get apiAddAnomaly => '$_baseUrl/addAnomaly';

  String get apiUpdateAnomaly => '$_baseUrl/updateAnomaly';

  String get apiDeleteAnomaly => '$_baseUrl/deleteAnomaly';

  // Offer APIs
  String get apiGetAllClientOffers => '$_baseUrl/getAllClientOffers';

  String get apiCreateOffer => '$_baseUrl/createOffer';

  String get apiUpdateOffer => '$_baseUrl/updateOffer';

  String get apiActivateOffer => '$_baseUrl/activateOffer';

  // Scheduled Notifications APIs
  String get apiGetClientScheduledNotifications =>
      '$_baseUrl/getClientScheduledNotifications';

  String get apiCreateScheduledNotification =>
      '$_baseUrl/createScheduledNotification';

  String get apiUpdateScheduledNotification =>
      '$_baseUrl/updateScheduledNotification';

  String get apiCancelScheduledNotification =>
      '$_baseUrl/cancelScheduledNotification';

  String get apiDeleteScheduledNotification =>
      '$_baseUrl/deleteScheduledNotification';

  String get apiUpdateAppConfig => '$_baseUrl/updateAppConfig';
}
