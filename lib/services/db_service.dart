import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Single source of truth for auth.
/// Primary: Laravel API (via ApiService)
/// Fallback: Local SQLite (when server unreachable)
class DbService {
  static final _db = DatabaseHelper.instance;

  static String _hash(String pw) =>
      sha256.convert(utf8.encode(pw)).toString();

  // ══════════════════════════════════════════════════════════════════════════
  // REGISTER
  // ══════════════════════════════════════════════════════════════════════════

  /// Called by auth_screen after ApiService.register succeeds.
  /// Saves user locally so offline login still works.
  static Future<void> saveUserLocally({
    required String username,
    required String phone,
    required String password,
  }) async {
    await _db.insert(
      DatabaseHelper.tUsers,
      {
        'username'  : username.trim(),
        'phone'     : phone.trim(),
        'password'  : _hash(password),
        'created_at': DateTime.now().toIso8601String(),
      },
      conflict: ConflictAlgorithm.ignore, // don't fail if already saved
    );
  }

  /// Offline-only registration (when server unreachable).
  static Future<String?> registerLocally({
    required String username,
    required String phone,
    required String password,
  }) async {
    final uname  = username.trim();
    final uphone = phone.trim();

    final dupUser = await _db.query(
      DatabaseHelper.tUsers,
      where: 'LOWER(username) = LOWER(?)', whereArgs: [uname]);
    if (dupUser.isNotEmpty) return 'Username already taken.';

    final dupPhone = await _db.query(
      DatabaseHelper.tUsers,
      where: 'phone = ?', whereArgs: [uphone]);
    if (dupPhone.isNotEmpty) return 'Phone number already registered.';

    final userId = await _db.insert(DatabaseHelper.tUsers, {
      'username'  : uname,
      'phone'     : uphone,
      'password'  : _hash(password),
      'created_at': DateTime.now().toIso8601String(),
    });

    // Create local session (no token)
    await _db.delete(DatabaseHelper.tSessions);
    await _db.insert(DatabaseHelper.tSessions, {
      'id'          : 1,
      'user_id'     : userId,
      'username'    : uname,
      'phone'       : uphone,
      'token'       : '',
      'logged_in_at': DateTime.now().toIso8601String(),
    });
    return null;
  }

  // ══════════════════════════════════════════════════════════════════════════
  // LOGIN
  // ══════════════════════════════════════════════════════════════════════════

  /// Save session after a successful Laravel login.
  /// Called by ApiService after it gets the token + user from Laravel.
  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    // Also save the user locally so offline login works next time
    await _db.insert(
      DatabaseHelper.tUsers,
      {
        'username'  : user['username'] as String,
        'phone'     : user['phone']    as String? ?? '',
        'password'  : '', // we don't store plaintext; Laravel handles auth
        'created_at': DateTime.now().toIso8601String(),
      },
      conflict: ConflictAlgorithm.ignore,
    );

    // Get the local user_id (may differ from Laravel id)
    final localRows = await _db.query(
      DatabaseHelper.tUsers,
      where: 'LOWER(username) = LOWER(?)',
      whereArgs: [user['username'] as String],
    );
    final localUserId = localRows.isNotEmpty
        ? localRows.first['id'] as int
        : user['id'] as int? ?? 1;

    // Save session with token
    await _db.delete(DatabaseHelper.tSessions);
    await _db.insert(DatabaseHelper.tSessions, {
      'id'          : 1,
      'user_id'     : localUserId,
      'username'    : user['username'] as String,
      'phone'       : user['phone']    as String? ?? '',
      'token'       : token,
      'logged_in_at': DateTime.now().toIso8601String(),
    });
  }

  /// Offline login — checks local SQLite only.
  static Future<String?> loginLocally({
    required String username,
    required String password,
  }) async {
    if (username.trim().isEmpty) return 'Please enter your username.';
    if (password.isEmpty)        return 'Please enter your password.';

    final rows = await _db.query(
      DatabaseHelper.tUsers,
      where: 'LOWER(username) = LOWER(?) AND password = ?',
      whereArgs: [username.trim(), _hash(password)],
    );
    if (rows.isEmpty) return 'Incorrect username or password.';

    final user = rows.first;
    await _db.delete(DatabaseHelper.tSessions);
    await _db.insert(DatabaseHelper.tSessions, {
      'id'          : 1,
      'user_id'     : user['id'] as int,
      'username'    : user['username'] as String,
      'phone'       : user['phone']    as String? ?? '',
      'token'       : '',
      'logged_in_at': DateTime.now().toIso8601String(),
    });
    return null;
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SESSION GETTERS
  // ══════════════════════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final rows = await _db.query(
      DatabaseHelper.tSessions,
      where: 'id = ?', whereArgs: [1]);
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  static Future<int?> getCurrentUserId() async {
    final user = await getCurrentUser();
    return user?['user_id'] as int?;
  }

  static Future<String?> getApiToken() async {
    final user = await getCurrentUser();
    return user?['token'] as String?;
  }

  static Future<bool> isLoggedIn() async =>
      (await getCurrentUser()) != null;

  // ══════════════════════════════════════════════════════════════════════════
  // LOGOUT
  // ══════════════════════════════════════════════════════════════════════════

  static Future<void> logout() async {
    await _db.delete(DatabaseHelper.tSessions);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // RESET PASSWORD
  // ══════════════════════════════════════════════════════════════════════════

  static Future<String?> resetPassword({
    required String username,
    required String phone,
    required String newPassword,
  }) async {
    final rows = await _db.query(
      DatabaseHelper.tUsers,
      where: 'LOWER(username) = LOWER(?) AND phone = ?',
      whereArgs: [username.trim(), phone.trim()],
    );
    if (rows.isEmpty) return 'No account found with that username and phone.';
    await _db.update(
      DatabaseHelper.tUsers,
      {'password': _hash(newPassword)},
      where: 'id = ?', whereArgs: [rows.first['id']],
    );
    return null;
  }
  static Future<void> saveOrder(Map<String, dynamic> order) async {
  final prefs = await SharedPreferences.getInstance();
  final existing = prefs.getString('orders');
  List<dynamic> orders = [];
  if (existing != null) {
    orders = jsonDecode(existing);
  }
  orders.add(order);
  await prefs.setString('orders', jsonEncode(orders));
}

static Future<List<Map<String, dynamic>>> getOrders() async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString('orders');
  if (data == null) return [];
  final decoded = jsonDecode(data) as List<dynamic>;
  return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
}

static Future<void> updateOrderStatus(String orderId, String newStatus) async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString('orders');
  if (data == null) return;
  List<dynamic> orders = jsonDecode(data);
  for (int i = 0; i < orders.length; i++) {
    if (orders[i]['id'] == orderId) {
      orders[i]['status'] = newStatus;
      break;
    }
  }
  await prefs.setString('orders', jsonEncode(orders));
}

static Future<void> cancelOrder(String orderId) async {
  await updateOrderStatus(orderId, 'cancelled');
}
// ═══════════════════════════════════════════════════════════════════════════
// NOTIFICATION STORAGE
// ═══════════════════════════════════════════════════════════════════════════

static Future<void> saveNotification(Map<String, dynamic> notification) async {
  final prefs = await SharedPreferences.getInstance();
  final existing = prefs.getString('notifications');
  List<dynamic> notifications = existing != null ? jsonDecode(existing) : [];
  notifications.insert(0, notification); // bago sa taas
  await prefs.setString('notifications', jsonEncode(notifications));
}

static Future<List<Map<String, dynamic>>> getNotifications() async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString('notifications');
  if (data == null) return [];
  final decoded = jsonDecode(data) as List<dynamic>;
  return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
}

static Future<void> deleteNotification(int index) async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString('notifications');
  if (data == null) return;
  List<dynamic> notifications = jsonDecode(data);
  if (index >= 0 && index < notifications.length) {
    notifications.removeAt(index);
    await prefs.setString('notifications', jsonEncode(notifications));
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PAYMENT HISTORY STORAGE
// ═══════════════════════════════════════════════════════════════════════════

static Future<void> savePaymentHistory(Map<String, dynamic> payment) async {
  final prefs = await SharedPreferences.getInstance();
  final existing = prefs.getString('payment_history');
  List<dynamic> payments = existing != null ? jsonDecode(existing) : [];
  payments.insert(0, payment); // bago sa taas
  await prefs.setString('payment_history', jsonEncode(payments));
}

static Future<List<Map<String, dynamic>>> getPaymentHistory() async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString('payment_history');
  if (data == null) return [];
  final decoded = jsonDecode(data) as List<dynamic>;
  return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
}
}