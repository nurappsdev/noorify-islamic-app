import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:first_project/core/utils/stream_utils.dart';

class AdminUserRecord {
  const AdminUserRecord({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;
}

class AdminRoleService {
  AdminRoleService._();

  static final AdminRoleService instance = AdminRoleService._();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  final Map<String, AdminUserRecord> _users = <String, AdminUserRecord>{};

  Future<void> ensureUserProfile(User? user) async {
    if (!_firebaseReady || user == null) return;
    final existing = _users[user.uid]?.data ?? const <String, dynamic>{};
    _users[user.uid] = AdminUserRecord(
      id: user.uid,
      data: {
        ...existing,
        'uid': user.uid,
        'email': user.email,
        'display_name': user.displayName,
        'photo_url': user.photoURL,
        'role': existing['role'] ?? 'user',
        'updated_at': DateTime.now().toUtc(),
        'last_sign_in_at': DateTime.now().toUtc(),
        'created_at': existing['created_at'] ?? DateTime.now().toUtc(),
      },
    );
  }

  Future<bool> isCurrentUserAdmin() async {
    if (!_firebaseReady) return false;
    final user = _auth.currentUser;
    if (user == null) return false;

    return _isAdminFromMap(_users[user.uid]?.data);
  }

  Stream<bool> watchCurrentUserAdmin() {
    if (!_firebaseReady) return broadcastValueStream(false);
    final user = _auth.currentUser;
    if (user == null) return broadcastValueStream(false);
    return broadcastValueStream(_isAdminFromMap(_users[user.uid]?.data));
  }

  /// Live stream of registered local user records for the admin panel.
  Stream<List<AdminUserRecord>> watchAllUsers() {
    return broadcastValueStream(_users.values.toList());
  }

  /// Grants or revokes the local admin role.
  Future<void> setUserRole(String uid, String role) async {
    final existing = _users[uid]?.data ?? <String, dynamic>{'uid': uid};
    _users[uid] = AdminUserRecord(
      id: uid,
      data: {...existing, 'role': role, 'updated_at': DateTime.now().toUtc()},
    );
  }

  bool isAdminData(Map<String, dynamic>? data) => _isAdminFromMap(data);

  bool _isAdminFromMap(Map<String, dynamic>? data) {
    if (data == null) return false;

    final role = (data['role'] ?? '').toString().trim().toLowerCase();
    if (role == 'admin' || role == 'super_admin' || role == 'superadmin') {
      return true;
    }

    final isAdmin = data['is_admin'];
    if (isAdmin is bool) return isAdmin;

    final roles = data['roles'];
    if (roles is Iterable) {
      return roles
          .map((value) => value.toString().trim().toLowerCase())
          .contains('admin');
    }

    return false;
  }
}
