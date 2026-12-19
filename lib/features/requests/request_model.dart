import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus { pending, completed, cancelled }

RequestStatus requestStatusFromString(String s) {
  switch (s) {
    case 'completed':
      return RequestStatus.completed;
    case 'cancelled':
      return RequestStatus.cancelled;
    default:
      return RequestStatus.pending;
  }
}

String requestStatusToString(RequestStatus s) => s.toString().split('.').last;

class RequestModel {
  final String id;
  final String fromUid;
  final String fromName;
  final String toUid;
  final String toName;
  final String bloodGroup;
  final int units;
  final String hospitalName;
  final String reason;
  final RequestStatus status;
  final DateTime createdAt;

  RequestModel({
    required this.id,
    required this.fromUid,
    required this.fromName,
    required this.toUid,
    required this.toName,
    required this.bloodGroup,
    required this.units,
    required this.hospitalName,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory RequestModel.fromMap(String id, Map<String, dynamic> map) {
    return RequestModel(
      id: id,
      fromUid: map['fromUid'] ?? '',
      fromName: map['fromName'] ?? 'Unknown',
      toUid: map['toUid'] ?? '',
      toName: map['toName'] ?? 'Unknown',
      bloodGroup: map['bloodGroup'] ?? '',
      units: map['units'] ?? 1,
      hospitalName: map['hospitalName'] ?? '',
      reason: map['reason'] ?? '',
      status: requestStatusFromString(map['status'] ?? 'pending'),
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}