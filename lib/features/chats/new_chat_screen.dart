import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import 'chats_provider.dart';

class NewChatScreen extends ConsumerWidget {
  const NewChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('New Chat', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: SafeArea(
        child: usersAsync.when(
          data: (users) {
            if (users.isEmpty) {
              return Center(
                child: Text('Koi aur user registered nahi hai',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: context.sp(14))),
              );
            }
            return ListView.builder(
              padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final u = users[index];
                final name = u['fullName'] ?? 'Unknown';
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.surfaceTint,
                    child: Icon(Icons.person, color: AppColors.primary),
                  ),
                  title: Text(name, style: AppTextStyles.heading3.copyWith(fontSize: context.sp(14))),
                  subtitle: Text(u['email'] ?? '', style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(12))),
                  onTap: () async {
                    final chatId = await ref
                        .read(newChatControllerProvider.notifier)
                        .startChat(u['id'], name);
                    if (chatId != null && context.mounted) {
                      Navigator.of(context).pushReplacementNamed(
                        AppRoutes.chatDetail,
                        arguments: {'chatId': chatId, 'otherName': name},
                      );
                    }
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          error: (e, _) => Center(child: Text('Users load nahi ho sake')),
        ),
      ),
    );
  }
}