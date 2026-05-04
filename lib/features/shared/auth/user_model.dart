// lib/features/shared/auth/user_model.dart

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String dateOfBirth;
  final int age;
  final String role;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.dateOfBirth,
    required this.age,
    required this.role,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      gender: map['gender'] as String? ?? '',
      dateOfBirth: map['dateOfBirth'] as String? ?? '',
      age: map['age'] as int? ?? 0,
      role: map['role'] as String? ?? 'customer',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'dateOfBirth': dateOfBirth,
      'age': age,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
