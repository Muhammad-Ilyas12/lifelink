import 'package:cloud_firestore/cloud_firestore.dart';

class DonationModel {
  final String id;
  final String bloodGroup;
  final DateTime donatedOn;
  final String status;

  const DonationModel({
    required this.id,
    required this.bloodGroup,
    required this.donatedOn,
    required this.status,
  });

  factory DonationModel.fromMap(String id, Map<String, dynamic> map) {
    return DonationModel(
      id: id,
      bloodGroup: map['bloodGroup'] ?? '—',
      donatedOn: (map['donatedOn'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'Completed',
    );
  }
}