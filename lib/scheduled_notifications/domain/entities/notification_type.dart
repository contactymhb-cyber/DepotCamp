enum NotificationType {
  lavage,
  photoshoot,
  vehicleOnline,
  newVisite;

  String get value {
    switch (this) {
      case NotificationType.lavage:
        return "lavage";
      case NotificationType.photoshoot:
        return "photoshoot";
      case NotificationType.vehicleOnline:
        return "vehicleOnline";
      case NotificationType.newVisite:
        return "newVisite";
    }
  }

  String get displayName {
    switch (this) {
      case NotificationType.lavage:
        return "Lavage";
      case NotificationType.photoshoot:
        return "Shooting";
      case NotificationType.vehicleOnline:
        return "Véhicule en ligne";
      case NotificationType.newVisite:
        return "Nouvelle visite";
    }
  }
}

extension NotificationTypeStringExtensions on String {
  NotificationType get toNotificationType {
    switch (toLowerCase()) {
      case "lavage":
        return NotificationType.lavage;
      case "photoshoot":
        return NotificationType.photoshoot;
      case "vehicleonline":
        return NotificationType.vehicleOnline;
      case "newvisite":
        return NotificationType.newVisite;
      default:
        throw Exception("Invalid notification type: $this");
    }
  }
}
