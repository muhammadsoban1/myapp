// lib/features/shared/auth/restaurant_model.dart

class RestaurantModel {
  final String uid;
  final String ownerName;
  final String restaurantName;
  final String cnic;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String cuisineType;
  final bool isApproved;
  final DateTime createdAt;

  RestaurantModel({
    required this.uid,
    required this.ownerName,
    required this.restaurantName,
    required this.cnic,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.cuisineType,
    required this.isApproved,
    required this.createdAt,
  });

  factory RestaurantModel.fromMap(Map<String, dynamic> map) {
    return RestaurantModel(
      uid: map['uid'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? '',
      restaurantName: map['restaurantName'] as String? ?? '',
      cnic: map['cnic'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      city: map['city'] as String? ?? '',
      cuisineType: map['cuisineType'] as String? ?? '',
      isApproved: map['isApproved'] as bool? ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'ownerName': ownerName,
      'restaurantName': restaurantName,
      'cnic': cnic,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'cuisineType': cuisineType,
      'isApproved': isApproved,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
