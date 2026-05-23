import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'db_service.dart';
import 'connectivity_service.dart';
import '../data/products_data.dart';

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, required this.quantity});
}

class CartService {
  static final _db = DatabaseHelper.instance;

  static final ValueNotifier<int> cartNotifier = ValueNotifier(0);
  static void _notify() => cartNotifier.value++;

  // ── Get all cart items for current user ────────────────────────────────────
  static Future<List<CartItem>> getCartItems() async {
    final userId = await DbService.getCurrentUserId();
    if (userId == null) return [];

    final rows = await _db.query(
      DatabaseHelper.tCart,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'added_at ASC',
    );

    final items = <CartItem>[];
    for (final row in rows) {
      final pid = row['product_id'] as String;
      final qty = row['quantity'] as int;
      try {
        final product = allProducts.firstWhere((p) => p.id == pid);
        items.add(CartItem(product: product, quantity: qty));
      } catch (_) {
        // product removed from catalog — silently skip
      }
    }
    return items;
  }

  // ── Add or increment — requires connectivity ───────────────────────────────
  static Future<bool> addToCart(Product product, {int quantity = 1}) async {
    // Block when offline
    final isOnline = await ConnectivityService.isOnline();
    if (!isOnline) return false;

    final userId = await DbService.getCurrentUserId();
    if (userId == null) return false;

    final existing = await _db.query(
      DatabaseHelper.tCart,
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, product.id],
    );

    if (existing.isNotEmpty) {
      final currentQty = existing.first['quantity'] as int;
      await _db.update(
        DatabaseHelper.tCart,
        {'quantity': currentQty + quantity},
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, product.id],
      );
    } else {
      await _db.insert(
        DatabaseHelper.tCart,
        {
          'user_id'   : userId,
          'product_id': product.id,
          'quantity'  : quantity,
          'added_at'  : DateTime.now().toIso8601String(),
        },
        conflict: ConflictAlgorithm.ignore,
      );
    }
    _notify();
    return true;
  }

  // ── Set quantity (0 = remove) ──────────────────────────────────────────────
  static Future<void> updateQuantity(String productId, int quantity) async {
    final userId = await DbService.getCurrentUserId();
    if (userId == null) return;

    if (quantity <= 0) {
      await removeFromCart(productId);
    } else {
      await _db.update(
        DatabaseHelper.tCart,
        {'quantity': quantity},
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
      );
      _notify();
    }
  }

  // ── Remove one item ────────────────────────────────────────────────────────
  static Future<void> removeFromCart(String productId) async {
    final userId = await DbService.getCurrentUserId();
    if (userId == null) return;

    await _db.delete(
      DatabaseHelper.tCart,
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
    _notify();
  }

  // ── Clear whole cart ───────────────────────────────────────────────────────
  static Future<void> clearCart() async {
    final userId = await DbService.getCurrentUserId();
    if (userId == null) return;

    await _db.delete(
      DatabaseHelper.tCart,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    _notify();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  static Future<int> getCartCount() async {
    final items = await getCartItems();
    int total = 0;
    for (final item in items) { total += item.quantity; }
    return total;
  }

  static Future<double> getTotal() async {
    final items = await getCartItems();
    double total = 0.0;
    for (final item in items) { total += item.product.price * item.quantity; }
    return total;
  }
}