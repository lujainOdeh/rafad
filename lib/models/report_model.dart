// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class ReportModel {
  const ReportModel({
    required this.report_id,
    required this.reporter_id,
    required this.reported_content_ref,
    this.decision,
    required this.status,
    required this.created_at,
  });

  final String report_id;
  final String reporter_id;
  final String reported_content_ref;
  final String? decision;
  final String status;
  final DateTime created_at;

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
    report_id: json['report_id'] as String,
    reporter_id: json['reporter_id'] as String,
    reported_content_ref: json['reported_content_ref'] as String,
    decision: json['decision'] as String?,
    status: json['status'] as String,
    created_at: dateTimeFromFirestore(json['created_at']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'report_id': report_id,
    'reporter_id': reporter_id,
    'reported_content_ref': reported_content_ref,
    'decision': decision,
    'status': status,
    'created_at': timestampFromDateTime(created_at),
  };
}
