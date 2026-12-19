import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String id;
  final List<String> participants;
  final Map<String, String> participantNames;
  final String lastMessage;
  final DateTime lastMessageTime;
  final Map<String, DateTime> lastRead;

  const ChatModel({
    required this.id,
    required this.participants,
    required this.participantNames,
    required this.lastMessage,
    required this.lastMessageTime,
    this.lastRead = const {},
  });

  factory ChatModel.fromMap(String id, Map<String, dynamic> map) {
    final rawLastRead = Map<String, dynamic>.from(map['lastRead'] ?? {});
    final lastRead = rawLastRead.map(
          (uid, ts) => MapEntry(uid, (ts as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0)),
    );

    return ChatModel(
      id: id,
      participants: List<String>.from(map['participants'] ?? []),
      participantNames: Map<String, String>.from(map['participantNames'] ?? {}),
      lastMessage: map['lastMessage'] ?? '',
      lastMessageTime: (map['lastMessageTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastRead: lastRead,
    );
  }

  String otherUserName(String currentUid) {
    final otherUid = participants.firstWhere((id) => id != currentUid, orElse: () => '');
    return participantNames[otherUid] ?? 'Unknown';
  }

  String otherUserId(String currentUid) {
    return participants.firstWhere((id) => id != currentUid, orElse: () => '');
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  factory MessageModel.fromMap(String id, Map<String, dynamic> map) {
    return MessageModel(
      id: id,
      senderId: map['senderId'] ?? '',
      text: map['text'] ?? '',
      sentAt: (map['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}