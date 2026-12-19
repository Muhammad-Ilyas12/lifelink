import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/photo_service.dart';

/// Circular avatar: shows the user's photo (stored in Firestore as Base64)
/// or falls back to initials. Safe to build while signed out.
class UserAvatar extends StatelessWidget {
  final String? uid;
  final String? name;
  final double radius;
  final bool editable;
  final bool loadPhoto;

  const UserAvatar({
    super.key,
    this.uid,
    this.name,
    this.radius = 24,
    this.editable = false,
    this.loadPhoto = true,
  });

  // Never uses "!" - returns null when nobody is signed in.
  String? get _uid => uid ?? FirebaseAuth.instance.currentUser?.uid;

  String _initials(String? n) {
    final text = (n ?? '').trim();
    if (text.isEmpty) return '?';
    final parts = text.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Widget _circle(String? displayName, Uint8List? bytes) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFFFEBEE),
      backgroundImage: bytes != null ? MemoryImage(bytes) : null,
      child: bytes == null
          ? Text(
        _initials(displayName),
        style: TextStyle(
          color: const Color(0xFFC62828),
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.7,
        ),
      )
          : null,
    );
  }

  Widget _withPhoto(String? displayName, String id) {
    if (!loadPhoto) return _circle(displayName, null);
    // photoStream already gives the Base64 string (or null)
    return StreamBuilder<String?>(
      stream: PhotoService().photoStream(id),
      builder: (context, snap) {
        Uint8List? bytes;
        final b64 = snap.data;
        if (b64 != null && b64.isNotEmpty) {
          try {
            bytes = base64Decode(b64);
          } catch (_) {}
        }
        return _circle(displayName, bytes);
      },
    );
  }

  Widget _withName(String id) {
    if (name != null) return _withPhoto(name, id);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(id).snapshots(),
      builder: (context, snap) {
        final n = snap.data?.data()?['fullName'] as String?;
        return _withPhoto(n, id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = _uid;
    // Signed out (e.g. during logout) -> plain placeholder, no Firestore calls.
    if (id == null) return _circle(name, null);

    final avatar = _withName(id);
    if (!editable) return avatar;

    return GestureDetector(
      onTap: () async {
        try {
          await PhotoService().pickAndSave(id);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
            );
          }
        }
      },
      child: Stack(
        children: [
          avatar,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: Color(0xFFC62828), shape: BoxShape.circle),
              child: Icon(Icons.camera_alt, size: radius * 0.4, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}