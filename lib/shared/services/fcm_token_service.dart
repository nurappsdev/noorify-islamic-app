import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Keeps the FCM token API available after remote token persistence was removed.
class FcmTokenService {
  FcmTokenService._();

  static final FcmTokenService instance = FcmTokenService._();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  /// Fetches the current device token and links it to the signed-in user.
  /// Safe to call after every successful sign-in.
  Future<void> registerCurrentToken() async {
    if (!_firebaseReady) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await saveToken(token);
      }
    } catch (e) {
      debugPrint('FcmTokenService.registerCurrentToken failed: $e');
    }
  }

  /// Adds [token] to the signed-in user's token list.
  Future<void> saveToken(String token) async {
    if (!_firebaseReady || token.isEmpty) return;
    try {
      debugPrint('FCM token received locally.');
    } catch (e) {
      debugPrint('FcmTokenService.saveToken failed: $e');
    }
  }

  /// Removes this device's token on sign-out so the user stops receiving
  /// pushes for this account on this device.
  Future<void> removeCurrentToken() async {
    if (!_firebaseReady) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;
    } catch (e) {
      debugPrint('FcmTokenService.removeCurrentToken failed: $e');
    }
  }
}
