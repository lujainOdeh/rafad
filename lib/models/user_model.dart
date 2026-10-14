// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class UserModel {
  const UserModel({
    required this.uid,
    this.national_id,
    required this.full_name,
    required this.phone,
    required this.email,
    required this.roles,
    required this.account_status,
    required this.created_at,
  });

  final String uid;
  final String? national_id;
  final String full_name;
  final String phone;
  final String email;
  final List<String> roles;
  final String account_status;
  final DateTime created_at;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        uid: json['uid'] as String,
        national_id: json['national_id'] as String?,
        full_name: json['full_name'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        roles: List<String>.from(json['roles'] as List<dynamic>),
        account_status: json['account_status'] as String,
        created_at: dateTimeFromFirestore(json['created_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'uid': uid,
        'national_id': national_id,
        'full_name': full_name,
        'phone': phone,
        'email': email,
        'roles': roles,
        'account_status': account_status,
        'created_at': timestampFromDateTime(created_at),
      };
}