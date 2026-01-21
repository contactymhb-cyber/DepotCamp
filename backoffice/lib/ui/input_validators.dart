class InputValidators {
  // First Name Validator
  static String? validateFirstName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le prénom est requis';
    }
    if (value.trim().length < 2) {
      return 'Le prénom doit contenir au moins 2 caractères';
    }
    if (value.trim().length > 50) {
      return 'Le prénom ne peut pas dépasser 50 caractères';
    }
    if (!RegExp(r"^[a-zA-ZÀ-ÿ\s'-]+$").hasMatch(value)) {
      return 'Le prénom contient des caractères invalides';
    }
    return null;
  }

  // Last Name Validator
  static String? validateLastName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le nom est requis';
    }
    if (value.trim().length < 2) {
      return 'Le nom doit contenir au moins 2 caractères';
    }
    if (value.trim().length > 50) {
      return 'Le nom ne peut pas dépasser 50 caractères';
    }
    if (!RegExp(r"^[a-zA-ZÀ-ÿ\s'-]+$").hasMatch(value)) {
      return 'Le nom contient des caractères invalides';
    }
    return null;
  }

  // Email Validator
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'L\'email est requis';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Email invalide';
    }
    if (value.trim().length > 100) {
      return 'L\'email ne peut pas dépasser 100 caractères';
    }
    return null;
  }

  // French Phone Number Validator
  static String? validatePhoneFrance(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le numéro de téléphone est requis';
    }

    // Remove all spaces, dots, and dashes for validation
    String cleaned = value.replaceAll(RegExp(r'[\s.-]'), '');

    // Check for French phone formats
    // +33 6/7 XX XX XX XX or 06/07 XX XX XX XX
    final frenchPhoneRegex = RegExp(r'^(?:(?:\+33|0033)[67]\d{8}|0[67]\d{8})$');

    if (!frenchPhoneRegex.hasMatch(cleaned)) {
      return 'Numéro de téléphone français invalide';
    }
    return null;
  }

  // French Vehicle Plate Validator
  static String? validateVehiclePlateFrance(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La plaque d\'immatriculation est requise';
    }

    String cleaned = value.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

    // New format: AA-123-AA or old format: 1234 AA 12
    final newPlateRegex = RegExp(r'^[A-Z]{2}\d{3}[A-Z]{2}$');
    final oldPlateRegex = RegExp(r'^\d{1,4}[A-Z]{2,3}\d{2}$');

    if (!newPlateRegex.hasMatch(cleaned) && !oldPlateRegex.hasMatch(cleaned)) {
      return 'Format de plaque invalide (ex: AB-123-CD)';
    }
    return null;
  }

  // Vehicle Model Validator
  static String? validateVehicleModel(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le modèle du véhicule est requis';
    }
    if (value.trim().length < 1) {
      return 'Le modèle doit contenir au moins 1 caractère';
    }
    if (value.trim().length > 50) {
      return 'Le modèle ne peut pas dépasser 50 caractères';
    }
    if (!RegExp(r'^[a-zA-Z0-9À-ÿ\s\-\.]+$').hasMatch(value)) {
      return 'Le modèle contient des caractères invalides';
    }
    return null;
  }

  // Vehicle Brand Validator
  static String? validateVehicleBrand(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La marque du véhicule est requise';
    }
    if (value.trim().length < 2) {
      return 'La marque doit contenir au moins 2 caractères';
    }
    if (value.trim().length > 50) {
      return 'La marque ne peut pas dépasser 50 caractères';
    }
    if (!RegExp(r'^[a-zA-Z0-9À-ÿ\s\-\.&]+$').hasMatch(value)) {
      return 'La marque contient des caractères invalides';
    }
    return null;
  }

  // Latitude Validator
  static String? validateLatitude(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La latitude est requise';
    }

    final latitude = double.tryParse(value);
    if (latitude == null) {
      return 'La latitude doit être un nombre';
    }

    if (latitude < -90 || latitude > 90) {
      return 'La latitude doit être entre -90 et 90';
    }
    return null;
  }

  static String? validateVehicleLocation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "La localisation du véhicule est requise.";
    }
    return null;
  }

  static String? validateNotificationTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Le titre de la notification est requis.";
    }
    return null;
  }

  static String? validateNotificationMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Le message de la notification est requis.";
    }
    return null;
  }

  // Longitude Validator
  static String? validateLongitude(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La longitude est requise';
    }

    final longitude = double.tryParse(value);
    if (longitude == null) {
      return 'La longitude doit être un nombre';
    }

    if (longitude < -180 || longitude > 180) {
      return 'La longitude doit être entre -180 et 180';
    }
    return null;
  }

  // Price Validator
  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le prix est requis';
    }

    // Remove spaces and replace comma with dot for parsing
    String cleaned = value.replaceAll(' ', '').replaceAll(',', '.');

    final price = double.tryParse(cleaned);
    if (price == null) {
      return 'Le prix doit être un nombre';
    }

    if (price < 0) {
      return 'Le prix ne peut pas être négatif';
    }

    if (price > 999999999) {
      return 'Le prix est trop élevé';
    }

    // Check for maximum 2 decimal places
    if (cleaned.contains('.') && cleaned.split('.')[1].length > 2) {
      return 'Maximum 2 décimales autorisées';
    }

    return null;
  }

  // Optional validators (return null if empty, validate if not)

  static String? validatePriceOptional(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }
    return validatePrice(value);
  }

  static String? validateVehiclePlateOptional(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }
    return validateVehiclePlateFrance(value);
  }
}
