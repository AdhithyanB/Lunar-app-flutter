// lib/features/auth/models/user_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String pincode;
  final String role;
  final bool isBlocked;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    this.email = '',
    this.phone = '',
    this.address = '',
    this.city = '',
    this.pincode = '',
    this.role = 'customer',
    this.isBlocked = false,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    // Safe string extraction — handles any type
    String safeString(dynamic val) {
      if (val == null) return '';
      if (val is String) return val;
      return val.toString();
    }

    return UserModel(
      uid:       safeString(map['uid']),
      name:      safeString(map['name']),
      email:     safeString(map['email']),
      phone:     safeString(map['phone']),
      address:   safeString(map['address']),
      city:      safeString(map['city']),
      pincode:   safeString(map['pincode']),
      role:      safeString(map['role']).isEmpty ? 'customer' : safeString(map['role']),
      isBlocked: map['isBlocked'] as bool? ?? false,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'uid':       uid,
    'name':      name,
    'email':     email,
    'phone':     phone,
    'address':   address,
    'city':      city,
    'pincode':   pincode,
    'role':      role,
    'isBlocked': isBlocked,
    'createdAt': FieldValue.serverTimestamp(),
  };
}