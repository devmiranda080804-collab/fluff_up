import 'database_helper.dart';
import 'db_service.dart';
import 'cart_service.dart';

class OrderService {
  static final _db = DatabaseHelper.instance;

  static Future<int?> placeOrder({
    required double total,
    required String address,
    required String email,
    required String phone,
    required String paymentMethod,
    required List<CartItem> items,
    String? stripePaymentId,
  }) async {
    final uid = await DbService.getCurrentUserId();
    if (uid == null) return null;

    final orderId = await _db.insert(DatabaseHelper.tOrders, {
      'user_id'        : uid,
      'total'          : total,
      'address'        : address,
      'email'          : email,
      'phone'          : phone,
      'payment_method' : paymentMethod,
      'status'         : 'confirmed',
      'ordered_at'     : DateTime.now().toIso8601String(),
    });

    for (final item in items) {
      await _db.insert(DatabaseHelper.tOrderItems, {
        'order_id'    : orderId,
        'product_id'  : item.product.id,
        'product_name': item.product.name,
        'price'       : item.product.price,
        'quantity'    : item.quantity,
      });
    }
    return orderId;
  }

  static Future<List<Map<String, dynamic>>> getMyOrders() async {
    final uid = await DbService.getCurrentUserId();
    if (uid == null) return [];
    return _db.query(
      DatabaseHelper.tOrders,
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'ordered_at DESC',
    );
  }
}