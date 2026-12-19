import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../auth/auth_provider.dart';
import '../home/home_provider.dart';
import 'chat_model.dart';

final chatsProvider = StreamProvider<List<ChatModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).userChats(user.uid).map(
        (list) => list.map((m) => ChatModel.fromMap(m['id'], m)).toList(),
  );
});

/// Chat start karne ke liye sab dusre registered users ki list.
final allUsersProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final currentUid = ref.watch(authStateProvider).value?.uid;
  return ref.watch(firestoreServiceProvider).allUsers().map(
        (list) => list.where((u) => u['id'] != currentUid).toList(),
  );
});

final chatMessagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, chatId) {
  return ref.watch(firestoreServiceProvider).chatMessages(chatId).map(
        (list) => list.map((m) => MessageModel.fromMap(m['id'], m)).toList(),
  );
});

class NewChatController extends StateNotifier<AsyncValue<void>> {
  NewChatController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<String?> startChat(String otherUid, String otherName) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return null;
    final currentName = user.displayName ?? 'User';
    return _ref.read(firestoreServiceProvider).getOrCreateChat(user.uid, currentName, otherUid, otherName);
  }
}

final newChatControllerProvider = StateNotifierProvider<NewChatController, AsyncValue<void>>((ref) {
  return NewChatController(ref);
});

class MessageSendController extends StateNotifier<AsyncValue<void>> {
  MessageSendController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<void> send(String chatId, String text) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null || text.trim().isEmpty) return;
    try {
      await _ref.read(firestoreServiceProvider).sendMessage(
        chatId,
        user.uid,
        user.displayName ?? 'Someone',
        text.trim(),
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
// chats_provider.dart mein add karo (mojooda providers ke sath):

final chatDocProvider = StreamProvider.family<ChatModel?, String>((ref, chatId) {
  return ref.watch(firestoreServiceProvider).chatStream(chatId).map(
        (data) => data != null ? ChatModel.fromMap(chatId, data) : null,
  );
});

class ChatReadController {
  ChatReadController(this._ref);
  final Ref _ref;

  Future<void> markAsRead(String chatId) async {
    final uid = _ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    await _ref.read(firestoreServiceProvider).markChatAsRead(chatId, uid);
  }
}

final chatReadControllerProvider = Provider((ref) => ChatReadController(ref));

final messageSendControllerProvider =
StateNotifierProvider<MessageSendController, AsyncValue<void>>((ref) {
  return MessageSendController(ref);
});