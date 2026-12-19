import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Storage ke sath seedha kaam sirf ye service karti hai.
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProfileImage(String uid, File imageFile) async {
    final ref = _storage.ref().child('profile_images/$uid.jpg');
    await ref.putFile(imageFile);
    return ref.getDownloadURL();
  }
}