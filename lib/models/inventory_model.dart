// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class InventoryModel {
  const InventoryModel({
    required this.item_id,
    required this.owner_id,
    required this.managing_entity_id,
    required this.name,
    required this.category,
    required this.type,
    required this.status,
    required this.available_from,
    this.lending_duration,
  });

  final String item_id;
  final String owner_id;
  final String managing_entity_id;
  final String name;
  final String category;
  final String type;
  final String status;
  final DateTime available_from;
  final int? lending_duration;

  factory InventoryModel.fromJson(Map<String, dynamic> json) => InventoryModel(
        item_id: json['item_id'] as String,
        owner_id: json['owner_id'] as String,
        managing_entity_id: json['managing_entity_id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        type: json['type'] as String,
        status: json['status'] as String,
        available_from: dateTimeFromFirestore(json['available_from']),
        lending_duration: (json['lending_duration'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'item_id': item_id,
        'owner_id': owner_id,
        'managing_entity_id': managing_entity_id,
        'name': name,
        'category': category,
        'type': type,
        'status': status,
        'available_from': timestampFromDateTime(available_from),
        'lending_duration': lending_duration,
      };
}
