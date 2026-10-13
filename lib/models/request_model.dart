import 'package:cloud_firestore/cloud_firestore.dart';

class RequestModel {
  const RequestModel({
    required this.id,
    required this.equipmentId,
    required this.requesterId,
    required this.ownerId,
    required this.requestType,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
  });

  final String id;
  final String equipmentId;
  final String requesterId;
  final String ownerId;
  final String requestType;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: json['id'] as String? ?? '',
      equipmentId: json['equipmentId'] as String? ?? '',
      requesterId: json['requesterId'] as String? ?? '',
      ownerId: json['ownerId'] as String? ?? '',
      requestType: json['requestType'] as String? ?? '',
      status: json['status'] as String? ?? '',
      startDate: _dateTimeFromJson(json['startDate']),
      endDate: _dateTimeFromJson(json['endDate']),
      createdAt: _dateTimeFromJson(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'equipmentId': equipmentId,
      'requesterId': requesterId,
      'ownerId': ownerId,
      'requestType': requestType,
      'status': status,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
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