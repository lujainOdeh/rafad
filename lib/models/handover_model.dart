// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class HandoverModel {
  const HandoverModel({
    required this.handover_id,
    required this.request_id,
    required this.scheduled_time,
    required this.location,
    required this.handover_status,
  });

  final String handover_id;
  final String request_id;
  final DateTime scheduled_time;
  final String location;
  final String handover_status;

  factory HandoverModel.fromJson(Map<String, dynamic> json) => HandoverModel(
        handover_id: json['handover_id'] as String,
        request_id: json['request_id'] as String,
        scheduled_time: dateTimeFromFirestore(json['scheduled_time']),
        location: json['location'] as String,
        handover_status: json['handover_status'] as String,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'handover_id': handover_id,
        'request_id': request_id,
        'scheduled_time': timestampFromDateTime(scheduled_time),
        'location': location,
        'handover_status': handover_status,
      };
}
