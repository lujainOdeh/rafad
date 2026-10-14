// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class LoanModel {
  const LoanModel({
    required this.loan_id,
    required this.request_id,
    required this.item_id,
    required this.handover_id,
    required this.owner_id,
    required this.borrower_id,
    required this.status,
    required this.start_date,
    required this.due_date,
    this.returned_at,
  });

  final String loan_id;
  final String request_id;
  final String item_id;
  final String handover_id;
  final String owner_id;
  final String borrower_id;
  final String status;
  final DateTime start_date;
  final DateTime due_date;
  final DateTime? returned_at;

  factory LoanModel.fromJson(Map<String, dynamic> json) => LoanModel(
        loan_id: json['loan_id'] as String,
        request_id: json['request_id'] as String,
        item_id: json['item_id'] as String,
        handover_id: json['handover_id'] as String,
        owner_id: json['owner_id'] as String,
        borrower_id: json['borrower_id'] as String,
        status: json['status'] as String,
        start_date: dateTimeFromFirestore(json['start_date']),
        due_date: dateTimeFromFirestore(json['due_date']),
        returned_at: nullableDateTimeFromFirestore(json['returned_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'loan_id': loan_id,
        'request_id': request_id,
        'item_id': item_id,
        'handover_id': handover_id,
        'owner_id': owner_id,
        'borrower_id': borrower_id,
        'status': status,
        'start_date': timestampFromDateTime(start_date),
        'due_date': timestampFromDateTime(due_date),
        'returned_at': nullableTimestampFromDateTime(returned_at),
      };
}
