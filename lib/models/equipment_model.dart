import 'package:cloud_firestore/cloud_firestore.dart';

class EquipmentModel {
  const EquipmentModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.ownerId,
    required this.imageUrl,
    required this.type,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String ownerId;
  final String imageUrl;
  final String type;
  final String status;
  final DateTime createdAt;

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      type: json['type'] as String? ?? '',
      status: json['status'] as String? ?? '',
      createdAt: _dateTimeFromJson(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'ownerId': ownerId,
      'imageUrl': imageUrl,
      'type': type,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static DateTime _dateTimeFromJson(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.parse(value);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}