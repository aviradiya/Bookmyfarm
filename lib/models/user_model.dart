import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.uid,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.role = 'customer',
    this.photoUrl = '',
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String photoUrl;
  final DateTime? createdAt;

  bool get isCustomer => role == 'customer';
  bool get isOwner => role == 'owner' || role == 'farm_owner';
  bool get isAdmin => role == 'admin' || role == 'super_admin';

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    final rawDate = map['createdAt'];
    DateTime? date;
    if (rawDate is Timestamp) date = rawDate.toDate();
    if (rawDate is DateTime) date = rawDate;
    return UserModel(
      uid: uid,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      role: map['role'] as String? ?? 'customer',
      photoUrl: map['photoUrl'] as String? ?? '',
      createdAt: date,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'photoUrl': photoUrl,
        'createdAt': createdAt == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(createdAt!),
      };

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? role,
    String? photoUrl,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
    );
  }
}
