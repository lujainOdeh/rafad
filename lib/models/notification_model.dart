// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class NotificationModel {
  const NotificationModel({
    required this.notification_id,
    required this.recipient_uid,
    required this.title_body,
    required this.event_id,
    required this.is_read,
    required this.delivery_status,
    required this.created_at,
  });

  final String notification_id;
  final String recipient_uid;
  final String title_body;
  final String event_id;
  final bool is_read;
  final String delivery_status;
  final DateTime created_at;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        notification_id: json['notification_id'] as String,
        recipient_uid: json['recipient_uid'] as String,
        title_body: json['title_body'] as String,
        event_id: json['event_id'] as String,
        is_read: json['is_read'] as bool,
        delivery_status: json['delivery_status'] as String,
        created_at: dateTimeFromFirestore(json['created_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'notification_id': notification_id,
        'recipient_uid': recipient_uid,
        'title_body': title_body,
        'event_id': event_id,
        'is_read': is_read,
        'delivery_status': delivery_status,
        'created_at': timestampFromDateTime(created_at),
      };
}
