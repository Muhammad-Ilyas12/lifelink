import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/message_bubble.dart';
import '../auth/auth_provider.dart';
import 'chats_provider.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String otherName;

  const ChatDetailScreen({super.key, required this.chatId, required this.otherName});

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Chat khulte hi "maine dekh liya" mark ho jata hai — is se doosre
    // banda ko blue double-tick dikhna shuru ho jayega.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatReadControllerProvider).markAsRead(widget.chatId);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _textController.text;
    if (text.trim().isEmpty) return;
    ref.read(messageSendControllerProvider.notifier).send(widget.chatId, text);
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatMessagesProvider(widget.chatId));
    final chatAsync = ref.watch(chatDocProvider(widget.chatId));
    final currentUserId = ref.watch(authStateProvider).value?.uid ?? '';

    // Naya message aane par bhi "read" mark hota rahe (agar chat khuli hai).
    ref.listen(chatMessagesProvider(widget.chatId), (previous, next) {
      final prevCount = previous?.value?.length ?? 0;
      final nextCount = next.value?.length ?? 0;
      if (nextCount > prevCount) {
        ref.read(chatReadControllerProvider).markAsRead(widget.chatId);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.otherName, style: AppTextStyles.heading3.copyWith(fontSize: context.sp(15))),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messagesAsync.when(
                data: (messages) {
                  final chat = chatAsync.value;
                  final otherUid = chat?.otherUserId(currentUserId) ?? '';
                  final otherLastRead = chat?.lastRead[otherUid];

                  return ListView.builder(
                    padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = msg.senderId == currentUserId;

                      // Message tab "seen" hai jab doosre ka last-read time
                      // is message ke bhejne ke time se aage ya barabar ho.
                      final isSeen = isMe &&
                          otherLastRead != null &&
                          !otherLastRead.isBefore(msg.sentAt);

                      return MessageBubble(message: msg, isMe: isMe, isSeen: isSeen);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (e, _) => const Center(child: Text('Messages load nahi ho sakay')),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.all(context.w(AppConstants.paddingS)),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        style: TextStyle(fontSize: context.sp(14)),
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          filled: true,
                          fillColor: AppColors.scaffoldBg,
                          contentPadding: EdgeInsets.symmetric(horizontal: context.w(14), vertical: context.h(10)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(context.w(AppConstants.radiusPill)),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    SizedBox(width: context.w(8)),
                    CircleAvatar(
                      radius: context.w(22),
                      backgroundColor: AppColors.primary,
                      child: IconButton(
                        icon: Icon(Icons.send, color: Colors.white, size: context.w(18)),
                        onPressed: _send,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}