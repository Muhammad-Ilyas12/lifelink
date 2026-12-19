import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifelink/services/presence_service.dart';
// import 'package:lifelink/services/push_notification_service.dart';
import '../../services/firestore_service.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_provider.dart';


/// Live app-wide stats (Total Donors / Lives Saved) — Firestore se real-time.
final appStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  return ref.watch(firestoreServiceProvider).appStats;
});

/// Logged-in user ka naam greeting ke liye — authStateProvider se derive hota hai,
/// alag se dobara fetch nahi karna padta.
final userNameProvider = Provider<String>((ref) {
  final user = ref.watch(authStateProvider).value;
  return user?.displayName?.split(' ').first ?? 'Donor';
});

final presenceServiceProvider = Provider<PresenceService>((ref) => PresenceService());

/// Kisi bhi UID ka live online status — donor cards, chat list, profile waghera
/// sab isi ek provider se same real-time data lete hain.
final onlineStatusProvider = StreamProvider.family<bool, String>((ref, uid) {
  return ref.watch(presenceServiceProvider).isOnline(uid);
});

final totalDonorsCountProvider = StreamProvider<int>((ref) {
  return ref
      .watch(firestoreServiceProvider)
      .allUsers()
      .map((list) => list.length);
});

final myLivesSavedProvider = StreamProvider<int>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref
      .watch(firestoreServiceProvider)
      .userDocStream(uid)
      .map((d) => (d['livesSaved'] as num?)?.toInt() ?? 0);
});

// final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) => PushNotificationService());