import 'package:cloud_firestore/cloud_firestore.dart';

DateTime dateTimeFromFirestore(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.parse(value);
  }
  throw FormatException('Expected a Firestore timestamp or DateTime', value);
}

DateTime? nullableDateTimeFromFirestore(Object? value) {
  if (value == null) {
    return null;
  }
  return dateTimeFromFirestore(value);
}

Timestamp timestampFromDateTime(DateTime value) => Timestamp.fromDate(value);

Timestamp? nullableTimestampFromDateTime(DateTime? value) {
  if (value == null) {
    return null;
  }
  return Timestamp.fromDate(value);
}
