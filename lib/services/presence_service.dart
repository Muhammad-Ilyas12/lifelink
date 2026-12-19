import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class PresenceService {
  final FirebaseDatabase _rtdb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    'https://lifelink-c0755-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  StreamSubscription<DatabaseEvent>? _connectionSub;

  Map<String, Object> _state(String state) => {
    'state': state,
    'lastChanged': ServerValue.timestamp,
  };

  /// Call once after login. Keeps the user online while connected and
  /// lets the server mark them offline automatically if the connection drops.
  void initPresence(String uid) {
    _connectionSub?.cancel();
    final myStatusRef = _rtdb.ref('status/$uid');
    final connectedRef = _rtdb.ref('.info/connected');

    _connectionSub = connectedRef.onValue.listen(
          (event) async {
        final connected = event.snapshot.value == true;
        if (!connected) return;
        try {
          await myStatusRef.onDisconnect().set(_state('offline'));
          await myStatusRef.set(_state('online'));
        } catch (e) {
          debugPrint('Presence write failed: $e');
        }
      },
      onError: (e) => debugPrint('Presence connection error: $e'),
    );
  }

  Future<void> setOnline(String uid) async {
    try {
      await _rtdb.ref('status/$uid').set(_state('online'));
    } catch (e) {
      debugPrint('Presence setOnline failed: $e');
    }
  }

  Future<void> setOffline(String uid) async {
    try {
      await _rtdb.ref('status/$uid').set(_state('offline'));
    } catch (e) {
      debugPrint('Presence setOffline failed: $e');
    }
  }

  void stop() {
    _connectionSub?.cancel();
    _connectionSub = null;
  }

  Stream<bool> isOnline(String uid) {
    return _rtdb
        .ref('status/$uid/state')
        .onValue
        .map((event) => event.snapshot.value == 'online');
  }
}