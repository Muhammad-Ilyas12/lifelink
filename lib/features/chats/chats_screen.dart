import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../auth/auth_provider.dart';
import 'chats_provider.dart';
import 'chat_actions.dart';

class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(chatsProvider);
    final currentUid = ref.watch(authStateProvider).value?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.newChat),
        child: const Icon(Icons.add_comment_outlined, color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Chats', style: AppTextStyles.heading2.copyWith(fontSize: context.sp(20))),
              SizedBox(height: context.h(AppConstants.paddingM)),
              Expanded(
                child: chatsAsync.when(
                  data: (chats) {
                    if (chats.isEmpty) {
                      return Center(
                        child: Text('No chats yet. Tap + to start a new chat.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
                      );
                    }
                    return ListView.separated(
                      itemCount: chats.length,
                      separatorBuilder: (_, __) => Divider(color: AppColors.divider, height: 1),
                      itemBuilder: (context, index) {
                        final chat = chats[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.surfaceTint,
                            child: Icon(Icons.person, color: AppColors.primary),
                          ),
                          trailing: Text(
                            _formatChatTime(chat.lastMessageTime),
                            style: TextStyle(fontSize: context.sp(11), color: AppColors.textHint),
                          ),
                          title: Text(chat.otherUserName(currentUid),
                              style: AppTextStyles.heading3.copyWith(fontSize: context.sp(15))),
                          subtitle: Text(
                            chat.lastMessage.isEmpty ? 'Start a conversation' : chat.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13)),
                          ),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.chatDetail,
                            arguments: {'chatId': chat.id, 'otherName': chat.otherUserName(currentUid)},
                          ),
                          // Long-press: shows the "Delete chat" option
                          onLongPress: () => showChatOptions(context, ref, chat.id),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  error: (e, _) => const Center(child: Text('Could not load chats')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatChatTime(DateTime t) {
    final now = DateTime.now();
    final isToday = t.year == now.year && t.month == now.month && t.day == now.day;

    if (isToday) {
      final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
      final m = t.minute.toString().padLeft(2, '0');
      final period = t.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $period';
    }
    return '${t.day}/${t.month}';
  }
}