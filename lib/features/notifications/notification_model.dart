import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final bool isRead;
  final String type; // 'donor', 'request', 'message', 'reminder'
  final String? chatId;     // only for 'message' notifications
  final String? senderName; // only for 'message' notifications

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
    required this.type,
    this.chatId,
    this.senderName,
  });

  factory NotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return NotificationModel(
      id: id,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      time: (map['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] ?? false,
      type: map['type'] ?? 'reminder',
      chatId: map['chatId'],
      senderName: map['senderName'],
    );
  }
}