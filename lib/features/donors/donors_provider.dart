import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../auth/auth_provider.dart';
import 'donor_model.dart';

final usersDirectoryProvider = StreamProvider<List<DonorModel>>((ref) {
  return ref.watch(firestoreServiceProvider).allUsers().map(
        (list) => list.map((m) => DonorModel.fromMap(m['id'], m)).toList(),
  );
});

final selectedBloodGroupProvider = StateProvider<String>((ref) => 'All');
final donorSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredDonorsProvider = Provider<AsyncValue<List<DonorModel>>>((ref) {
  final usersAsync = ref.watch(usersDirectoryProvider);
  final bloodGroup = ref.watch(selectedBloodGroupProvider);
  final query = ref.watch(donorSearchQueryProvider).toLowerCase();
  final currentUid = ref.watch(authStateProvider).value?.uid;

  return usersAsync.whenData((users) {
    return users.where((u) {
      final isNotMe = u.id != currentUid;
      final matchesGroup = bloodGroup == 'All' || u.bloodGroup == bloodGroup;
      final matchesSearch = query.isEmpty || u.name.toLowerCase().contains(query);
      return isNotMe && matchesGroup && matchesSearch;
    }).toList();
  });
});