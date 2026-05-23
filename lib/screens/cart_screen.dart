import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/db_service.dart';
import 'checkout_screen.dart';
import 'doctor_chat_screen.dart';
import '../services/connectivity_service.dart';

class CartScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  const CartScreen({super.key, this.onNavigate});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<CartItem> _items = [];
  bool _loading = true;
  String _username = '';
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _load();
    _loadUser();
    _checkConnectivity();

    CartService.cartNotifier.addListener(_load);

    ConnectivityService.statusStream.listen((online) {
      if (mounted) {
        setState(() => _isOnline = online);
      }
    });
  }

  Future<void> _checkConnectivity() async {
    final online = await ConnectivityService.isOnline();
    if (mounted) {
      setState(() => _isOnline = online);
    }
  }

  @override
  void dispose() {
    CartService.cartNotifier.removeListener(_load);
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await DbService.getCurrentUser();
    if (user != null && mounted) {
      setState(() => _username = user['username'] as String? ?? '');
    }
  }

  Future<void> _load() async {
    final items = await CartService.getCartItems();
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  double get _subtotal =>
      _items.fold(0.0, (s, i) => s + i.product.price * i.quantity);

  double get _shipping => _items.isEmpty ? 0 : 4.99;

  double get _total => _subtotal + _shipping;

  Future<void> _updateQty(CartItem item, int delta) async {
    final newQty = item.quantity + delta;
    await CartService.updateQuantity(item.product.id, newQty);
  }

  Future<void> _removeItem(CartItem item) async {
    await CartService.removeFromCart(item.product.id);
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      drawer: AppDrawer(
        username: _username,
        onNavigate: widget.onNavigate,
        context: context,
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5A623).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Color(0xFFF5A623),
              size: 16,
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              'Cart',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.045,
              ),
            ),
            SizedBox(width: sw * 0.02),
            Icon(
              Icons.shopping_cart_outlined,
              color: const Color(0xFFF5A623),
              size: sw * 0.05,
            ),
          ],
        ),
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Text('Clear Cart?'),
                    content:
                        const Text('Remove all items from your cart?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Clear',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (ok == true) {
                  await CartService.clearCart();
                }
              },
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
        ],
      ),

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFF5A623),
              ),
            )
          : _items.isEmpty
              ? _buildEmpty(sw)
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.all(sw * 0.04),
                        itemCount: _items.length,
                        itemBuilder: (_, i) => _CartItemCard(
                          item: _items[i],
                          sw: sw,
                          onIncrease: () =>
                              _updateQty(_items[i], 1),
                          onDecrease: () =>
                              _updateQty(_items[i], -1),
                          onRemove: () =>
                              _removeItem(_items[i]),
                        ),
                      ),
                    ),

                    // ───────── SUMMARY ─────────
                    Container(
                      padding: EdgeInsets.all(sw * 0.05),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, -3),
                          )
                        ],
                      ),
                      child: Column(
                        children: [

                          // OFFLINE BANNER
                          if (!_isOnline)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                              margin:
                                  const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade400,
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.wifi_off,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Offline — Checkout disabled',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          _SummaryRow(
                            'Subtotal',
                            '₱${_subtotal.toStringAsFixed(2)}',
                            sw,
                          ),

                          SizedBox(height: sw * 0.02),

                          _SummaryRow(
                            'Shipping',
                            '₱${_shipping.toStringAsFixed(2)}',
                            sw,
                          ),

                          SizedBox(height: sw * 0.02),

                          const Divider(),

                          SizedBox(height: sw * 0.02),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '₱${_total.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: sw * 0.045,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          const Color(0xFFF5A623),
                                    ),
                                  ),
                                  Text(
                                    'Total Amount',
                                    style: TextStyle(
                                      fontSize: sw * 0.028,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),

                              // CHECKOUT BUTTON
                              GestureDetector(
                                onTap: !_isOnline
                                    ? () {
                                        ScaffoldMessenger.of(
                                                context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'No internet. Cannot checkout offline.',
                                            ),
                                            backgroundColor:
                                                Colors.red,
                                          ),
                                        );
                                      }
                                    : () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                CheckoutScreen(
                                              items: _items,
                                              subtotal: _subtotal,
                                              shipping: _shipping,
                                              total: _total,
                                              onNavigate:
                                                  widget.onNavigate,
                                            ),
                                          ),
                                        ),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: sw * 0.08,
                                    vertical: sw * 0.035,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _isOnline
                                        ? const Color(0xFFF5A623)
                                        : Colors.grey.shade300,
                                    borderRadius:
                                        BorderRadius.circular(30),
                                  ),
                                  child: Text(
                                    'Checkout',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: sw * 0.038,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmpty(double sw) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: sw * 0.22, color: Colors.grey.shade300),
          SizedBox(height: sw * 0.04),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: sw * 0.045,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final double sw;

  const _SummaryRow(this.label, this.value, this.sw);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: sw * 0.033, color: Colors.grey)),
        Text(value,
            style: TextStyle(
                fontSize: sw * 0.033,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final double sw;
  final VoidCallback onIncrease, onDecrease, onRemove;

  const _CartItemCard({
    required this.item,
    required this.sw,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final p = item.product;

    return Container(
      margin: EdgeInsets.only(bottom: sw * 0.03),
      padding: EdgeInsets.all(sw * 0.035),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [

          // PRODUCT IMAGE
          Container(
            width: sw * 0.18,
            height: sw * 0.18,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              p.icon,
              size: sw * 0.08,
              color: const Color(0xFFF5A623),
            ),
          ),

          SizedBox(width: sw * 0.03),

          // PRODUCT INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  p.name,
                  style: TextStyle(
                    fontSize: sw * 0.036,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: sw * 0.01),

                Text(
                  '₱${p.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: sw * 0.032,
                    color: const Color(0xFFF5A623),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: sw * 0.025),

                // QUANTITY CONTROLS
                Row(
                  children: [

                    // MINUS
                    GestureDetector(
                      onTap: onDecrease,
                      child: Container(
                        width: sw * 0.075,
                        height: sw * 0.075,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.remove, size: 18),
                      ),
                    ),

                    SizedBox(width: sw * 0.03),

                    // QUANTITY
                    Text(
                      item.quantity.toString(),
                      style: TextStyle(
                        fontSize: sw * 0.04,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(width: sw * 0.03),

                    // PLUS
                    GestureDetector(
                      onTap: onIncrease,
                      child: Container(
                        width: sw * 0.075,
                        height: sw * 0.075,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5A623),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // REMOVE BUTTON
          IconButton(
            onPressed: onRemove,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}