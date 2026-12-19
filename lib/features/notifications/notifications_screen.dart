import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/notification_tile.dart';
import '../auth/auth_provider.dart';
import 'notification_model.dart';
import 'notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markAllRead());
  }

  Future<void> _markAllRead() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final list = ref.read(notificationsProvider).value ?? [];
    for (final n in list.where((n) => !n.isRead)) {
      await ref.read(firestoreServiceProvider).markNotificationRead(user.uid, n.id);
    }
  }

  void _openNotification(NotificationModel n) {
    if (n.type == 'message' && (n.chatId ?? '').isNotEmpty) {
      // Open the chat with the person who sent the message
      Navigator.of(context).pushNamed(
        AppRoutes.chatDetail,
        arguments: {
          'chatId': n.chatId,
          'otherName': n.senderName ?? 'Chat',
        },
      );
    } else if (n.type == 'request' || n.type == 'donor') {
      Navigator.of(context).pushNamed(AppRoutes.myRequests);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Notifications', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
          child: notificationsAsync.when(
            data: (list) {
              if (list.isEmpty) {
                return Center(
                  child: Text('No notifications yet',
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
                );
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final n = list[index];
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openNotification(n),
                    child: NotificationTile(notification: n),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (e, _) => Center(
              child: Text('Could not load notifications',
                  style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
            ),
          ),
        ),
      ),
    );
  }
}