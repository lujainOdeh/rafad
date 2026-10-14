// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class DigitalLicenseModel {
  const DigitalLicenseModel({
    required this.license_id,
    required this.member_uid,
    required this.entity_id,
    required this.awqaf_approval_number,
    required this.issue_date,
    required this.expiry_date,
    required this.status,
  });

  final String license_id;
  final String member_uid;
  final String entity_id;
  final String awqaf_approval_number;
  final DateTime issue_date;
  final DateTime expiry_date;
  final String status;

  factory DigitalLicenseModel.fromJson(Map<String, dynamic> json) =>
      DigitalLicenseModel(
        license_id: json['license_id'] as String,
        member_uid: json['member_uid'] as String,
        entity_id: json['entity_id'] as String,
        awqaf_approval_number: json['awqaf_approval_number'] as String,
        issue_date: dateTimeFromFirestore(json['issue_date']),
        expiry_date: dateTimeFromFirestore(json['expiry_date']),
        status: json['status'] as String,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'license_id': license_id,
        'member_uid': member_uid,
        'entity_id': entity_id,
        'awqaf_approval_number': awqaf_approval_number,
        'issue_date': timestampFromDateTime(issue_date),
        'expiry_date': timestampFromDateTime(expiry_date),
        'status': status,
      };
}
