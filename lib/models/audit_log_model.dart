// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class AuditLogModel {
  const AuditLogModel({
    required this.log_id,
    required this.actor_id,
    required this.action,
    required this.target_id,
    required this.entity_snapshot,
    required this.created_at,
  });

  final String log_id;
  final String actor_id;
  final String action;
  final String target_id;
  final Map<String, dynamic> entity_snapshot;
  final DateTime created_at;

  factory AuditLogModel.fromJson(Map<String, dynamic> json) => AuditLogModel(
        log_id: json['log_id'] as String,
        actor_id: json['actor_id'] as String,
        action: json['action'] as String,
        target_id: json['target_id'] as String,
        entity_snapshot:
            Map<String, dynamic>.from(json['entity_snapshot'] as Map),
        created_at: dateTimeFromFirestore(json['created_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'log_id': log_id,
        'actor_id': actor_id,
        'action': action,
        'target_id': target_id,
        'entity_snapshot': entity_snapshot,
        'created_at': timestampFromDateTime(created_at),
      };
}
