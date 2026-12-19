import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../features/chats/chat_model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final bool isSeen;

  const MessageBubble({super.key, required this.message, required this.isMe, this.isSeen = false});

  String _formatTime(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: context.h(4)),
        padding: EdgeInsets.symmetric(horizontal: context.w(14), vertical: context.h(10)),
        constraints: BoxConstraints(maxWidth: context.screenWidth * 0.72),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.surfaceTint,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(context.w(AppConstants.radiusMedium)),
            topRight: Radius.circular(context.w(AppConstants.radiusMedium)),
            bottomLeft: Radius.circular(isMe ? context.w(AppConstants.radiusMedium) : 0),
            bottomRight: Radius.circular(isMe ? 0 : context.w(AppConstants.radiusMedium)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isMe ? Colors.white : AppColors.textPrimary,
                fontSize: context.sp(14),
              ),
            ),
            SizedBox(height: context.h(2)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.sentAt),
                  style: TextStyle(
                    color: isMe ? Colors.white70 : AppColors.textHint,
                    fontSize: context.sp(10),
                  ),
                ),
                // Sirf apne bheje hue messages par ticks dikhte hain —
                // jaisa WhatsApp mein hota hai, doosre ke message par nahi.
                if (isMe) ...[
                  SizedBox(width: context.w(3)),
                  Icon(
                    isSeen ? Icons.done_all : Icons.done,
                    size: context.w(13),
                    color: isSeen ? Colors.lightBlueAccent : Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}