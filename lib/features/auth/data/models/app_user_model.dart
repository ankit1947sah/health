import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/roles.dart' as roles_const;

class AppUserModel {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String role;

  AppUserModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory AppUserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] as String?,
      phone: data['phone'] as String?,
      role: data['role'] as String? ?? roles_const.AppRole.patient,
    );
  }
}

