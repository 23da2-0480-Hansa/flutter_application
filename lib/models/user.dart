import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String avatar;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = "",
    this.address = "",
    this.avatar = "",
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'address': address,
    'avatar': avatar,
    'createdAt': createdAt,
  };

  factory UserModel.fromJson(String id, Map<String, dynamic> json) {
    return UserModel(
      id: id,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      avatar: json['avatar'] ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
  
  // Create empty user
  static UserModel empty() {
    return UserModel(
      id: '',
      name: '',
      email: '',
      phone: '',
      address: '',
      avatar: '',
      createdAt: DateTime.now(),
    );
  }
  
  // Check if user is empty
  bool get isEmpty => id.isEmpty;
  
  bool get isNotEmpty => id.isNotEmpty;
}