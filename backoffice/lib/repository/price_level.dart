class PriceLevel {
  final String name;
  final int order;
  final int minPrice;
  final int maxPrice;
  final String message;
  final String colorCode;

  PriceLevel({
    required this.name,
    required this.order,
    required this.minPrice,
    required this.maxPrice,
    required this.message,
    required this.colorCode,
  });

  factory PriceLevel.fromMap(Map<String, dynamic> data) {
    return PriceLevel(
      name: data['name'] ?? '',
      order: data['order'] ?? 0,
      minPrice: data['minPrice'] ?? 0,
      maxPrice: data['maxPrice'] ?? 0,
      message: data['message'] ?? '',
      colorCode: data['colorCode'] ?? '#000000',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'order': order,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'message': message,
      'colorCode': colorCode,
    };
  }

  PriceLevel copyWith({
    String? name,
    int? order,
    int? minPrice,
    int? maxPrice,
    String? message,
    String? colorCode,
  }) {
    return PriceLevel(
      name: name ?? this.name,
      order: order ?? this.order,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      message: message ?? this.message,
      colorCode: colorCode ?? this.colorCode,
    );
  }

  @override
  String toString() {
    return 'PriceLevel{name: $name, order: $order, minPrice: $minPrice, maxPrice: $maxPrice, message: $message, colorCode: $colorCode}';
  }
}

