import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class PhotoService {
  final _db = FirebaseFirestore.instance;

  /// Picks an image from the gallery, shrinks it and saves it
  /// in user_photos/{uid}. Returns true if a photo was saved.
  Future<bool> pickAndSave(String uid) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 256,
      maxHeight: 256,
      imageQuality: 50,
    );
    if (picked == null) return false;

    final bytes = await picked.readAsBytes();
    if (bytes.length > 150 * 1024) {
      throw Exception('Image is too large. Please choose a smaller one.');
    }

    await _db.collection('user_photos').doc(uid).set({
      'data': base64Encode(bytes),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  Future<void> remove(String uid) =>
      _db.collection('user_photos').doc(uid).delete();

  Stream<String?> photoStream(String uid) => _db
      .collection('user_photos')
      .doc(uid)
      .snapshots()
      .map((d) => d.data()?['data'] as String?);
}