/// A row from the bookings table.
class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.startDate,
    required this.endDate,
    required this.pickupLocation,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.vehicleName,
    this.vehicleBrand,
    this.vehicleImage,
  });

  final String id;
  final String userId;
  final String vehicleId;
  final DateTime startDate;
  final DateTime endDate;
  final String pickupLocation;
  final double totalPrice;
  final String status;
  final DateTime createdAt;

  // Joined vehicle info (from a relational select)
  final String? vehicleName;
  final String? vehicleBrand;
  final String? vehicleImage;

  int get days => endDate.difference(startDate).inDays;

  String get displayVehicle =>
      '${vehicleBrand ?? ''} ${vehicleName ?? ''}'.trim();

  factory Booking.fromJson(Map<String, dynamic> json) {
    final vehicle = json['vehicles'] as Map<String, dynamic>?;
    return Booking(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      vehicleId: json['vehicle_id'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      pickupLocation: json['pickup_location'] as String,
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      vehicleName: vehicle?['name'] as String?,
      vehicleBrand: vehicle?['brand'] as String?,
      vehicleImage: (vehicle?['images'] as List<dynamic>?)?.isNotEmpty == true
          ? (vehicle!['images'] as List<dynamic>).first as String
          : null,
    );
  }
}