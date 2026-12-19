import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore ke sath seedha kaam sirf ye service karti hai —
/// providers isko call karte hain, UI kabhi seedha Firestore nahi chhuti.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// app_stats/summary document mein { totalDonors: int, livesSaved: int }
  Stream<Map<String, dynamic>> get appStats {
    return _db.collection('app_stats').doc('summary').snapshots().map(
          (doc) => doc.data() ?? {'totalDonors': 0, 'livesSaved': 0},
    );
  }

  Stream<List<Map<String, dynamic>>> get donors {
    return _db.collection('donors').snapshots().map(
          (snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
    );
  }
  // FirestoreService class ke andar add karo:

  Future<void> createUserProfile(String uid, Map<String, dynamic> data) {
    return _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }
  // FirestoreService class ke andar add karo:
  // FirestoreService class ke andar add karo:
  // FirestoreService class ke andar add karo:

  Future<void> setDonorProfile(String uid, Map<String, dynamic> data) {
    return _db.collection('donors').doc(uid).set(data, SetOptions(merge: true));
  }

  Future<void> removeDonorProfile(String uid) {
    return _db.collection('donors').doc(uid).delete();
  }

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('requests');

  Stream<List<Map<String, dynamic>>> sentRequests(String uid) {
    return _requests
        .where('fromUid', isEqualTo: uid)
        .snapshots()
        .map((snap) => _sortedByNewest(snap.docs));
  }

  Stream<List<Map<String, dynamic>>> incomingRequests(String uid) {
    return _requests
        .where('toUid', isEqualTo: uid)
        .snapshots()
        .map((snap) => _sortedByNewest(snap.docs));
  }

  List<Map<String, dynamic>> _sortedByNewest(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final list = docs.map((d) => {...d.data(), 'id': d.id}).toList();
    list.sort((a, b) {
      final ta = a['createdAt'];
      final tb = b['createdAt'];
      final da = ta is Timestamp ? ta.toDate() : DateTime.now();
      final db = tb is Timestamp ? tb.toDate() : DateTime.now();
      return db.compareTo(da);
    });
    return list;
  }

  // Apna livesSaved count barhao (sirf apne document mein, rules allow karte hain)
  Future<void> incrementMyLivesSaved(String uid) async {
    await _db.collection('users').doc(uid).set(
      {'livesSaved': FieldValue.increment(1)},
      SetOptions(merge: true),
    );
  }

// Apne user document ko live sunne ke liye
  Stream<Map<String, dynamic>> userDocStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snap) => snap.data() ?? <String, dynamic>{});
  }

  Future<void> createBloodRequest(Map<String, dynamic> data) async {
    data['createdAt'] = FieldValue.serverTimestamp();
    await _requests.add(data);
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    await _requests.doc(requestId).update({'status': status});
  }

  Future<void> deleteRequest(String requestId) async {
    await _requests.doc(requestId).delete();
  }
  Stream<Map<String, dynamic>?> userProfileStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) => doc.data());
  }



  Stream<List<Map<String, dynamic>>> userChats(String uid) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snap) => snap.docs.where((d) {
      final data = d.data();
      final hasMessage = (data['lastMessage'] ?? '').toString().isNotEmpty;
      final hiddenBy = List<String>.from(data['hiddenBy'] ?? const []);
      return hasMessage && !hiddenBy.contains(uid);
    }).map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Stream<List<Map<String, dynamic>>> allUsers() {
    return _db.collection('users').snapshots().map(
          (snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
    );
  }

  Future<String> getOrCreateChat(
      String currentUid,
      String currentName,
      String otherUid,
      String otherName,
      ) async {
    final sorted = [currentUid, otherUid]..sort();
    final chatId = sorted.join('_');
    final ref = _db.collection('chats').doc(chatId);
    final existing = await ref.get();

    if (!existing.exists) {
      await ref.set({
        'participants': sorted,
        'participantNames': {currentUid: currentName, otherUid: otherName},
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
      });
    }
    return chatId;
  }

  Stream<List<Map<String, dynamic>>> chatMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

/*  Future<void> sendMessage(String chatId, String senderId, String text) async {
    await _db.collection('chats').doc(chatId).collection('messages').add({
      'senderId': senderId,
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('chats').doc(chatId).update({
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    });
  }*/
  Future<void> sendMessage(String chatId, String senderId, String senderName, String text) async {
    await _db.collection('chats').doc(chatId).collection('messages').add({
      'senderId': senderId,
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('chats').doc(chatId).update({
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'hiddenBy': <String>[],
    });

    // Doosre participant ko message ki notification bhejo.
    final chatDoc = await _db.collection('chats').doc(chatId).get();
    final participants = List<String>.from(chatDoc.data()?['participants'] ?? []);
    final otherUid = participants.firstWhere((id) => id != senderId, orElse: () => '');

    if (otherUid.isNotEmpty) {
      await createNotification(otherUid, {
        'title': 'New Message',
        'body': '$senderName sent you a message.',
        'type': 'message',
        'chatId': chatId,
        'senderName': senderName,
      });
    }
  }

  Stream<List<Map<String, dynamic>>> donationHistory(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('donations')
        .orderBy('donatedOn', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Stream<List<Map<String, dynamic>>> notifications(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('time', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }
  Stream<Map<String, dynamic>?> chatStream(String chatId) {
    return _db.collection('chats').doc(chatId).snapshots().map((doc) => doc.data());
  }

  Future<void> markChatAsRead(String chatId, String uid) {
    return _db.collection('chats').doc(chatId).update({
      'lastRead.$uid': FieldValue.serverTimestamp(),
    });
  }

  // FirestoreService class ke andar add karo:

  Future<void> createNotification(String uid, Map<String, dynamic> data) {
    return _db.collection('users').doc(uid).collection('notifications').add({
      ...data,
      'time': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }



  Future<void> incrementLivesSaved() {
    return _db.collection('app_stats').doc('summary').set({
      'livesSaved': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }
  Future<void> markNotificationRead(String uid, String notifId) {
    return _db.collection('users').doc(uid).collection('notifications').doc(notifId).update({'isRead': true});
  }

  /// Hides the chat from this user's list only. The other person still sees it.
  Future<void> hideChatForUser(String chatId, String uid) {
    return _db.collection('chats').doc(chatId).update({
      'hiddenBy': FieldValue.arrayUnion([uid]),
    });
  }
}