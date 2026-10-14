// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class ConversationModel {
  const ConversationModel({
    required this.conversation_id,
    required this.message_id,
    required this.sender_id,
    required this.body,
    required this.created_at,
  });

  final String conversation_id;
  final String message_id;
  final String sender_id;
  final String body;
  final DateTime created_at;

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        conversation_id: json['conversation_id'] as String,
        message_id: json['message_id'] as String,
        sender_id: json['sender_id'] as String,
        body: json['body'] as String,
        created_at: dateTimeFromFirestore(json['created_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'conversation_id': conversation_id,
        'message_id': message_id,
        'sender_id': sender_id,
        'body': body,
        'created_at': timestampFromDateTime(created_at),
      };
}
