import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../auth/auth_provider.dart';

/// Long-press menu on a chat: shows "Delete chat", then asks for confirmation.
Future<void> showChatOptions(
    BuildContext context,
    WidgetRef ref,
    String chatId,
    ) async {
  final wantsDelete = await showModalBottomSheet<bool>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.danger),
            title: const Text('Delete chat',
                style: TextStyle(color: AppColors.danger)),
            onTap: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    ),
  );
  if (wantsDelete != true || !context.mounted) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete chat?'),
      content: const Text(
          'This chat will be removed from your list. The other person will still see it.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
  if (confirmed != true) return;

  final uid = ref.read(authStateProvider).value?.uid;
  if (uid == null) return;
  await ref.read(firestoreServiceProvider).hideChatForUser(chatId, uid);

  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Chat deleted')));
  }
}