import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'db_service.dart';
import '../data/products_data.dart';

class FavoritesService {
  static final _db = DatabaseHelper.instance;

  static final ValueNotifier<int> changeNotifier = ValueNotifier(0);
  static void _notify() => changeNotifier.value++;

  // ── Get all favorited product IDs for current user ─────────────────────────
  static Future<List<String>> getFavIds() async {
    final uid = await DbService.getCurrentUserId();
    if (uid == null) return [];
    final rows = await _db.query(
      DatabaseHelper.tFavorites,
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'created_at DESC',
    );
    return rows.map((r) => r['product_id'] as String).toList();
  }

  // ── Is this product favorited by current user? ────────────────────────────
  static Future<bool> isFavorite(String productId) async {
    final uid = await DbService.getCurrentUserId();
    if (uid == null) return false;
    final rows = await _db.query(
      DatabaseHelper.tFavorites,
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [uid, productId],
    );
    return rows.isNotEmpty;
  }

  // ── Toggle: true = added, false = removed ─────────────────────────────────
  static Future<bool> toggleFavorite(String productId) async {
    final uid = await DbService.getCurrentUserId();
    if (uid == null) return false;

    final already = await isFavorite(productId);
    if (already) {
      await _db.delete(
        DatabaseHelper.tFavorites,
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [uid, productId],
      );
      _notify();
      return false; // removed
    } else {
      await _db.insert(
        DatabaseHelper.tFavorites,
        {
          'user_id'   : uid,
          'product_id': productId,
          'created_at': DateTime.now().toIso8601String(),
        },
        conflict: ConflictAlgorithm.ignore,
      );
      _notify();
      return true; // added
    }
  }

  // ── Get full Product objects ───────────────────────────────────────────────
  static Future<List<Product>> getFavoriteProducts() async {
    final ids = await getFavIds();
    return allProducts.where((p) => ids.contains(p.id)).toList();
  }

  // ── Clear all favorites for current user ──────────────────────────────────
  static Future<void> clearAll() async {
    final uid = await DbService.getCurrentUserId();
    if (uid == null) return;
    await _db.delete(
      DatabaseHelper.tFavorites,
      where: 'user_id = ?',
      whereArgs: [uid],
    );
    _notify();
  }
}