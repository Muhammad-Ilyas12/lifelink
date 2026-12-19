import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../features/chats/chat_model.dart';

class ChatTile extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback onTap;

  const ChatTile({super.key, required this.chat, required this.onTap});

  String _formatTime(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.h(10)),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: context.w(24),
                  backgroundColor: AppColors.surfaceTint,
                  backgroundImage: chat.otherUserImage != null ? NetworkImage(chat.otherUserImage!) : null,
                  child: chat.otherUserImage == null
                      ? Icon(Icons.person, color: AppColors.primary, size: context.w(22))
                      : null,
                ),
                if (chat.isOnline)
                  Positioned(
                    right: 0, bottom: 0,
                    child: Container(
                      width: context.w(11), height: context.w(11),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: context.w(AppConstants.paddingM)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(chat.otherUserName, style: AppTextStyles.heading3.copyWith(fontSize: context.sp(15))),
                  SizedBox(height: context.h(2)),
                  Text(
                    chat.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(13)),
                  ),
                ],
              ),
            ),
            Text(_formatTime(chat.lastMessageTime),
                style: TextStyle(fontSize: context.sp(11), color: AppColors.textHint)),
          ],
        ),
      ),
    );
  }
}