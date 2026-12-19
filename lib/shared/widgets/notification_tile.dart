import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../features/notifications/notification_model.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const NotificationTile({super.key, required this.notification});

  IconData get _icon {
    switch (notification.type) {
      case 'donor':
        return Icons.bloodtype;
      case 'request':
        return Icons.check_circle;
      case 'message':
        return Icons.chat_bubble;
      default:
        return Icons.notifications;
    }
  }

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.h(AppConstants.paddingS)),
      padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
      decoration: BoxDecoration(
        color: notification.isRead ? AppColors.cardBg : AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: context.w(36), height: context.w(36),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(_icon, color: AppColors.primary, size: context.w(18)),
          ),
          SizedBox(width: context.w(AppConstants.paddingM)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notification.title, style: AppTextStyles.heading3.copyWith(fontSize: context.sp(13))),
                SizedBox(height: context.h(2)),
                Text(notification.body, style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(12))),
                SizedBox(height: context.h(4)),
                Text(_timeAgo(notification.time),
                    style: TextStyle(fontSize: context.sp(10), color: AppColors.textHint)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}