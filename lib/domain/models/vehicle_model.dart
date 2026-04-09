class VehicleModel {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double rating;
  final int reviewsCount;
  final String maxPower;
  final String fuelEfficiency;
  final String maxSpeed;
  final String acceleration;
  final String capacity;
  final String color;
  final String fuelType;
  final String gearType;
  final String imageUrl;
  final String specsSummary;

  VehicleModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    this.rating = 0.0,
    this.reviewsCount = 0,
    required this.maxPower,
    required this.fuelEfficiency,
    required this.maxSpeed,
    required this.acceleration,
    required this.capacity,
    required this.color,
    required this.fuelType,
    required this.gearType,
    required this.imageUrl,
    required this.specsSummary,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json, String documentId) {
    return VehicleModel(
      id: documentId,
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['reviewsCount'] as int? ?? 0,
      maxPower: json['maxPower'] as String? ?? '',
      fuelEfficiency: json['fuelEfficiency'] as String? ?? '',
      maxSpeed: json['maxSpeed'] as String? ?? '',
      acceleration: json['acceleration'] as String? ?? '',
      capacity: json['capacity'] as String? ?? '',
      color: json['color'] as String? ?? '',
      fuelType: json['fuelType'] as String? ?? '',
      gearType: json['gearType'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      specsSummary: json['specsSummary'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'brand': brand,
      'category': category,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'maxPower': maxPower,
      'fuelEfficiency': fuelEfficiency,
      'maxSpeed': maxSpeed,
      'acceleration': acceleration,
      'capacity': capacity,
      'color': color,
      'fuelType': fuelType,
      'gearType': gearType,
      'imageUrl': imageUrl,
      'specsSummary': specsSummary,
    };
  }
}
