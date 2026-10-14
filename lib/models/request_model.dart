// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class RequestModel {
  const RequestModel({
    required this.request_id,
    required this.requester_id,
    required this.request_type,
    this.item_id,
    required this.target_entity_id,
    required this.status,
    this.decision_notes,
    this.reviewed_by,
    required this.created_at,
  });

  final String request_id;
  final String requester_id;
  final String request_type;
  final String? item_id;
  final String target_entity_id;
  final String status;
  final String? decision_notes;
  final String? reviewed_by;
  final DateTime created_at;

  factory RequestModel.fromJson(Map<String, dynamic> json) => RequestModel(
        request_id: json['request_id'] as String,
        requester_id: json['requester_id'] as String,
        request_type: json['request_type'] as String,
        item_id: json['item_id'] as String?,
        target_entity_id: json['target_entity_id'] as String,
        status: json['status'] as String,
        decision_notes: json['decision_notes'] as String?,
        reviewed_by: json['reviewed_by'] as String?,
        created_at: dateTimeFromFirestore(json['created_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'request_id': request_id,
        'requester_id': requester_id,
        'request_type': request_type,
        'item_id': item_id,
        'target_entity_id': target_entity_id,
        'status': status,
        'decision_notes': decision_notes,
        'reviewed_by': reviewed_by,
        'created_at': timestampFromDateTime(created_at),
      };
}