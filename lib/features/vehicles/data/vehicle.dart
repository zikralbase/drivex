/// Immutable model representing a vehicle row from Supabase.
class Vehicle {
  const Vehicle({
    required this.id,
    this.ownerId,
    required this.name,
    required this.brand,
    this.modelYear,
    required this.type,
    required this.seats,
    required this.fuel,
    required this.transmission,
    required this.pricePerDay,
    this.description,
    required this.pickupLocations,
    required this.images,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String? ownerId;
  final String name;
  final String brand;
  final int? modelYear;
  final String type;
  final int seats;
  final String fuel;
  final String transmission;
  final double pricePerDay;
  final String? description;
  final List<String> pickupLocations;
  final List<String> images;
  final bool isActive;
  final DateTime createdAt;

  String get displayName => '$brand $name';

  String? get primaryImage => images.isNotEmpty ? images.first : null;

  /// Factory: map a Supabase row (`Map<String, dynamic>`) to a Vehicle.
  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String?,
      name: json['name'] as String,
      brand: json['brand'] as String,
      modelYear: json['model_year'] as int?,
      type: json['type'] as String,
      seats: (json['seats'] as num).toInt(),
      fuel: json['fuel'] as String,
      transmission: json['transmission'] as String,
      pricePerDay: (json['price_per_day'] as num).toDouble(),
      description: json['description'] as String?,
      pickupLocations:
          (json['pickup_locations'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      images: (json['images'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert back to a map for inserts/updates (used in Admin phase later).
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'brand': brand,
      'model_year': modelYear,
      'type': type,
      'seats': seats,
      'fuel': fuel,
      'transmission': transmission,
      'price_per_day': pricePerDay,
      'description': description,
      'pickup_locations': pickupLocations,
      'images': images,
      'is_active': isActive,
    };
  }
}