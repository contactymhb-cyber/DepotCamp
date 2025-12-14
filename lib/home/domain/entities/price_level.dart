import "package:equatable/equatable.dart";

/// Represents a single level in the price gauge
class PriceLevel extends Equatable {
  final String name;
  final int order;
  final double minPrice;
  final double maxPrice;
  final String message;
  final String colorCode;

  const PriceLevel({
    required this.name,
    required this.order,
    required this.minPrice,
    required this.maxPrice,
    required this.message,
    required this.colorCode,
  });

  @override
  List<Object?> get props => <Object?>[
    name,
    order,
    minPrice,
    maxPrice,
    message,
    colorCode,
  ];

  @override
  bool? get stringify => true;
}

