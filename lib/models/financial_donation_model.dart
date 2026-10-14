// ignore_for_file: non_constant_identifier_names

import 'firestore_model_helpers.dart';

class FinancialDonationModel {
  const FinancialDonationModel({
    required this.donation_id,
    this.donor_id,
    required this.entity_id,
    required this.amount,
    required this.currency,
    required this.payment_status,
    this.completed_at,
  });

  final String donation_id;
  final String? donor_id;
  final String entity_id;
  final double amount;
  final String currency;
  final String payment_status;
  final DateTime? completed_at;

  factory FinancialDonationModel.fromJson(Map<String, dynamic> json) =>
      FinancialDonationModel(
        donation_id: json['donation_id'] as String,
        donor_id: json['donor_id'] as String?,
        entity_id: json['entity_id'] as String,
        amount: (json['amount'] as num).toDouble(),
        currency: json['currency'] as String,
        payment_status: json['payment_status'] as String,
        completed_at: nullableDateTimeFromFirestore(json['completed_at']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'donation_id': donation_id,
        'donor_id': donor_id,
        'entity_id': entity_id,
        'amount': amount,
        'currency': currency,
        'payment_status': payment_status,
        'completed_at': nullableTimestampFromDateTime(completed_at),
      };
}
