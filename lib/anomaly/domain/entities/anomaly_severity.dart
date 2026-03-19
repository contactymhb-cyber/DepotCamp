import "package:flutter/material.dart";

/// Severity levels for anomalies
/// Stored in French in the database
enum AnomalySeverity {
  majeur,
  moyen,
  mineur;

  /// Get the French label for display
  String get label {
    switch (this) {
      case AnomalySeverity.majeur:
        return "MAJEUR";
      case AnomalySeverity.moyen:
        return "MOYEN";
      case AnomalySeverity.mineur:
        return "MINEUR";
    }
  }

  /// Get the color for the severity badge
  Color get color {
    switch (this) {
      case AnomalySeverity.majeur:
        return const Color(0xFFDE6868); // Red
      case AnomalySeverity.moyen:
        return const Color(0xFFEFC552); // Yellow/Orange
      case AnomalySeverity.mineur:
        return const Color(0xFF90C072); // Green
    }
  }

  /// Get the database value (French lowercase)
  String get value {
    switch (this) {
      case AnomalySeverity.majeur:
        return "majeur";
      case AnomalySeverity.moyen:
        return "moyen";
      case AnomalySeverity.mineur:
        return "mineur";
    }
  }

  /// Parse from database value
  static AnomalySeverity fromValue(String? value) {
    if (value == null) return AnomalySeverity.mineur; // Default to minor
    
    switch (value.toLowerCase()) {
      case "majeur":
        return AnomalySeverity.majeur;
      case "moyen":
        return AnomalySeverity.moyen;
      case "mineur":
        return AnomalySeverity.mineur;
      default:
        return AnomalySeverity.mineur; // Default to minor for unknown values
    }
  }

  /// Check if this is a critical severity (major)
  bool get isCritical => this == AnomalySeverity.majeur;

  /// Check if this is a warning severity (medium)
  bool get isWarning => this == AnomalySeverity.moyen;

  /// Check if this is an info severity (minor)
  bool get isInfo => this == AnomalySeverity.mineur;
}
