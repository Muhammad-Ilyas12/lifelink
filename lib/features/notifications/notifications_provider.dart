import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_provider.dart';
import '../home/home_provider.dart';
import 'notification_model.dart';

final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).notifications(user.uid).map(
        (list) => list.map((m) => NotificationModel.fromMap(m['id'], m)).toList(),
  );
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(notificationsProvider);
  return notificationsAsync.whenOrNull(
    data: (list) => list.where((n) => !n.isRead).length,
  ) ??
      0;
});