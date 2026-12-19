import 'dart:io';
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/storage_service.dart';
import '../auth/auth_provider.dart';
import '../home/home_provider.dart';
import 'donation_model.dart';

final donationHistoryProvider = StreamProvider<List<DonationModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).donationHistory(user.uid).map(
        (list) => list.map((m) => DonationModel.fromMap(m['id'], m)).toList(),
  );
});

final notificationsEnabledProvider = StateProvider<bool>((ref) => true);
final selectedLanguageProvider = StateProvider<String>((ref) => 'English');

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

/// Camera/Gallery se image pick karke Storage par upload karta hai,
/// phir Firestore users/{uid} document mein 'photoUrl' save karta hai.
class ProfileImageController extends StateNotifier<AsyncValue<void>> {
  ProfileImageController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<void> pickAndUpload(ImageSource source) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 75,       // thoda compress, taake upload fast ho
      maxWidth: 800,
    );
    if (pickedFile == null) return; // user ne cancel kiya

    state = const AsyncLoading();
    try {
      final file = File(pickedFile.path);
      final url = await _ref.read(storageServiceProvider).uploadProfileImage(user.uid, file);
      await _ref.read(firestoreServiceProvider).createUserProfile(user.uid, {'photoUrl': url});
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final profileImageControllerProvider =
StateNotifierProvider<ProfileImageController, AsyncValue<void>>((ref) {
  return ProfileImageController(ref);
});

/// User ka current photoUrl — Firestore se live fetch
final userPhotoUrlProvider = StreamProvider<String?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).userProfileStream(user.uid).map(
        (data) => data?['photoUrl'] as String?,
  );
});