class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'CUSTOMER',
    );
  }
}

class ServiceCategoryModel {
  final String id;
  final String name;
  final String code;
  final String description;
  final double basePrice;
  final String? iconName;

  ServiceCategoryModel({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.basePrice,
    this.iconName,
  });

  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      iconName: json['iconName'],
    );
  }
}

class NearbyMechanicModel {
  final String mechanicId;
  final String userId;
  final String mechanicName;
  final String shopName;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  final String status;
  final double rating;
  final int totalOrders;
  final double distanceKm;
  final int estimatedArrivalMinutes;

  NearbyMechanicModel({
    required this.mechanicId,
    required this.userId,
    required this.mechanicName,
    required this.shopName,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.rating,
    required this.totalOrders,
    required this.distanceKm,
    required this.estimatedArrivalMinutes,
  });

  factory NearbyMechanicModel.fromJson(Map<String, dynamic> json) {
    final coords = json['coordinates'] as Map<String, dynamic>? ?? {};
    return NearbyMechanicModel(
      mechanicId: json['mechanicId'] ?? '',
      userId: json['userId'] ?? '',
      mechanicName: json['mechanicName'] ?? '',
      shopName: json['shopName'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      latitude: (coords['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (coords['longitude'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'ONLINE',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      totalOrders: json['totalOrders'] ?? 0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      estimatedArrivalMinutes: json['estimatedArrivalMinutes'] ?? 0,
    );
  }
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String status;
  final double pickupLat;
  final double pickupLng;
  final String pickupAddress;
  final String vehicleType;
  final String? vehicleBrand;
  final String? vehiclePlate;
  final String? issueDescription;
  final double calculatedDistanceKm;
  final double servicePrice;
  final double sparepartPrice;
  final double totalCost;
  final String createdAt;
  final String? mechanicShopName;
  final String? mechanicName;
  final String? mechanicPhone;
  final String? serviceName;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.pickupLat,
    required this.pickupLng,
    required this.pickupAddress,
    required this.vehicleType,
    this.vehicleBrand,
    this.vehiclePlate,
    this.issueDescription,
    required this.calculatedDistanceKm,
    required this.servicePrice,
    required this.sparepartPrice,
    required this.totalCost,
    required this.createdAt,
    this.mechanicShopName,
    this.mechanicName,
    this.mechanicPhone,
    this.serviceName,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final mech = json['mechanic'] as Map<String, dynamic>?;
    final mechUser = mech?['user'] as Map<String, dynamic>?;
    final srv = json['service'] as Map<String, dynamic>?;

    return OrderModel(
      id: json['id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      status: json['status'] ?? 'PENDING',
      pickupLat: (json['pickupLat'] as num?)?.toDouble() ?? 0.0,
      pickupLng: (json['pickupLng'] as num?)?.toDouble() ?? 0.0,
      pickupAddress: json['pickupAddress'] ?? '',
      vehicleType: json['vehicleType'] ?? 'MOTOR',
      vehicleBrand: json['vehicleBrand'],
      vehiclePlate: json['vehiclePlate'],
      issueDescription: json['issueDescription'],
      calculatedDistanceKm: (json['calculatedDistanceKm'] as num?)?.toDouble() ?? 0.0,
      servicePrice: (json['servicePrice'] as num?)?.toDouble() ?? 0.0,
      sparepartPrice: (json['sparepartPrice'] as num?)?.toDouble() ?? 0.0,
      totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['createdAt'] ?? '',
      mechanicShopName: mech?['shopName'],
      mechanicName: mechUser?['name'],
      mechanicPhone: mechUser?['phone'],
      serviceName: srv?['name'],
    );
  }
}
