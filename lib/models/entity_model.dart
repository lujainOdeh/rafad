// ignore_for_file: non_constant_identifier_names

import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_model_helpers.dart';

class EntityModel {
  const EntityModel({
    required this.entity_id,
    required this.created_by_uid,
    required this.name,
    required this.type,
    required this.status,
    this.registration_source,
    this.licensing_authority,
    this.license_file_url,
    required this.location,
    required this.created_at,
  });

  final String entity_id;
  final String created_by_uid;
  final String name;
  final String type;
  final String status;
  final String? registration_source;
  final String? licensing_authority;
  final String? license_file_url;
  final GeoPoint location;
  final DateTime created_at;

  factory EntityModel.fromJson(Map<String, dynamic> json) => EntityModel(
        entity_id: json['entity_id'] as String,
        created_by_uid: json['created_by_uid'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        status: json['status'] as String,
        registration_source: json['registration_source'] as String?,
        licensing_authority: json['licensing_authority'] as String?,
        license_file_url: json['license_file_url'] as String?,
        location: json['location'] as GeoPoint,
        created_at: dateTimeFromFirestore(json['created_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'entity_id': entity_id,
        'created_by_uid': created_by_uid,
        'name': name,
        'type': type,
        'status': status,
        'registration_source': registration_source,
        'licensing_authority': licensing_authority,
        'license_file_url': license_file_url,
        'location': location,
        'created_at': timestampFromDateTime(created_at),
      };
}
