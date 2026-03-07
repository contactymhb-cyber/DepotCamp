const admin = require("firebase-admin");
admin.initializeApp();

// Import functions
const {createClient} = require("./createClient");
const {updateClient} = require("./updateClient");
const {deleteClient} = require("./deleteClient");
const {getAllClients} = require("./getAllClients");
const {saveFCMToken} = require("./saveFCMToken");
const {notifyGroup} = require("./notifyGroup");
const {notifyClient} = require("./notifyClient");
const {setMode} = require("./setMode");
const {updateReferrals} = require("./updateReferrals");
const {getAllNotifications} = require("./getAllNotifications");
const {getClientNotifications} = require("./getClientNotifications");
const {acceptImmediateSell} = require("./acceptImmediateSell");
const {updateSellPrice} = require("./updateSellPrice");
const {updateImmediateSellOffer} = require("./updateImmediateSellOffer");
const {verifyAdmin} = require("./verifyAdmin");
const {createAdmin} = require("./createAdmin");
const {deleteAdmin} = require("./deleteAdmin");
const {changePassword} = require("./changePassword");
const {resetPassword} = require("./resetPassword");
const {updateVehicleLocation} = require("./updateVehicleLocation");
const {verifyClient} = require("./verifyClient");
const {sendMessage} = require("./sendMessage");
const {markChatAsReadBySupport} = require("./markChatAsReadBySupport");
const {markChatAsReadByClient} = require("./markChatAsReadByClient");
const {markNotificationReadByClient} =
require("./markNotificationReadByClient");
const {boostSell} = require("./boostSell");
const {updatePriceGauge} = require("./updatePriceGauge");
const {addAnomaly} = require("./addAnomaly");
const {updateAnomaly} = require("./updateAnomaly");
const {deleteAnomaly} = require("./deleteAnomaly");
const {getClientAnomalies} = require("./getClientAnomalies");
const {markAnomalyAsRead} = require("./markAnomalyAsRead");
const {acceptOffer} = require("./acceptOffer");
const {activateOffer} = require("./activateOffer");
const {checkOffersScheduler} = require("./checkOffersScheduler");
const {createOffer} = require("./createOffer");
const {updateOffer} = require("./updateOffer");
const {getActiveOffer} = require("./getActiveOffer");
const {getAllClientOffers} = require("./getAllClientOffers");
const {rejectOffer} = require("./rejectOffer");
const {triggerOfferActivation} = require("./triggerOfferActivation");
const {sendOfferReminder} = require("./sendOfferReminder");
const {createScheduledNotification} = require("./createScheduledNotification");
const {updateScheduledNotification} = require("./updateScheduledNotification");
const {cancelScheduledNotification} = require("./cancelScheduledNotification");
const {deleteScheduledNotification} = require("./deleteScheduledNotification");
const {getClientScheduledNotifications} =
require("./getClientScheduledNotifications");
const {checkScheduledNotificationsScheduler} =
require("./checkScheduledNotificationsScheduler");
const {triggerScheduledNotification} =
require("./triggerScheduledNotification");
const {autoCancelScheduledNotification} =
require("./autoCancelScheduledNotification");
const {migrateAnomalySeverityLevels} =
require("./migrateAnomalySeverityLevels");
const {updateAppConfig} = require("./updateAppConfig");


// Export functions
exports.createClient = createClient;
exports.updateClient = updateClient;
exports.deleteClient = deleteClient;
exports.getAllClients = getAllClients;
exports.saveFCMToken = saveFCMToken;
exports.notifyGroup = notifyGroup;
exports.notifyClient = notifyClient;
exports.setMode = setMode;
exports.updateReferrals = updateReferrals;
exports.getAllNotifications = getAllNotifications;
exports.getClientNotifications = getClientNotifications;
exports.acceptImmediateSell = acceptImmediateSell;
exports.updateSellPrice = updateSellPrice;
exports.updateImmediateSellOffer = updateImmediateSellOffer;
exports.verifyAdmin = verifyAdmin;
exports.createAdmin = createAdmin;
exports.deleteAdmin = deleteAdmin;
exports.resetPassword = resetPassword;
exports.changePassword = changePassword;
exports.updateVehicleLocation = updateVehicleLocation;
exports.verifyClient = verifyClient;
exports.sendMessage = sendMessage;
exports.markChatAsReadBySupport = markChatAsReadBySupport;
exports.markChatAsReadByClient = markChatAsReadByClient;
exports.markNotificationReadByClient = markNotificationReadByClient;
exports.boostSell = boostSell;
exports.updatePriceGauge = updatePriceGauge;
exports.addAnomaly = addAnomaly;
exports.updateAnomaly = updateAnomaly;
exports.deleteAnomaly = deleteAnomaly;
exports.getClientAnomalies = getClientAnomalies;
exports.markAnomalyAsRead = markAnomalyAsRead;
exports.acceptOffer = acceptOffer;
exports.activateOffer = activateOffer;
exports.checkOffersScheduler = checkOffersScheduler;
exports.createOffer = createOffer;
exports.updateOffer = updateOffer;
exports.getActiveOffer = getActiveOffer;
exports.getAllClientOffers = getAllClientOffers;
exports.rejectOffer = rejectOffer;
exports.triggerOfferActivation = triggerOfferActivation;
exports.sendOfferReminder = sendOfferReminder;
exports.createScheduledNotification = createScheduledNotification;
exports.updateScheduledNotification = updateScheduledNotification;
exports.cancelScheduledNotification = cancelScheduledNotification;
exports.deleteScheduledNotification = deleteScheduledNotification;
exports.getClientScheduledNotifications = getClientScheduledNotifications;
exports.checkScheduledNotificationsScheduler =
checkScheduledNotificationsScheduler;
exports.triggerScheduledNotification = triggerScheduledNotification;
exports.autoCancelScheduledNotification = autoCancelScheduledNotification;
exports.migrateAnomalySeverityLevels = migrateAnomalySeverityLevels;
exports.updateAppConfig = updateAppConfig;
