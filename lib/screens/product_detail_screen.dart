import 'package:flutter/material.dart';
import '../data/products_data.dart';
import '../services/cart_service.dart';
import '../widgets/heart_button.dart';
import 'cart_screen.dart';
import '../services/connectivity_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final Function(int)? onNavigate;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.onNavigate,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  bool _addingToCart = false;
  int _cartCount = 0;

  @override
  void initState() {
    super.initState();
    _loadCartCount();
    CartService.cartNotifier.addListener(_loadCartCount);
  }

  @override
  void dispose() {
    CartService.cartNotifier.removeListener(_loadCartCount);
    super.dispose();
  }

  Future<void> _loadCartCount() async {
    final count = await CartService.getCartCount();
    if (mounted) setState(() => _cartCount = count);
  }

  Future<void> _addToCart() async {
  // Check internet connection first
  final isOnline = await ConnectivityService.isOnline();

  if (!isOnline) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Cannot add to cart while offline'),
          ],
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
    return;
  }

  setState(() => _addingToCart = true);

  final saved = await CartService.addToCart(
    widget.product,
    quantity: _quantity,
  );

  if (mounted) {
    setState(() => _addingToCart = false);

    if (saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.product.name} added to cart!'),
          backgroundColor: const Color(0xFFF5A623),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'View Cart',
            textColor: Colors.white,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CartScreen(onNavigate: widget.onNavigate),
              ),
            ),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to add items to cart'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

  double get _totalPrice => widget.product.price * _quantity;
  double get _discount =>
      ((widget.product.originalPrice - widget.product.price) / widget.product.originalPrice * 100);

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final p = widget.product;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top image area
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image hero with back + cart
                    Stack(
                      children: [
                        Container(
                          height: sw * 0.85,
                          width: double.infinity,
                          color: Colors.grey.shade100,
                          child: Center(
                            child: Icon(p.icon, size: sw * 0.4,
                                color: p.iconColor.withOpacity(0.5)),
                          ),
                        ),
                        // Back button
                        Positioned(
                          top: 12, left: 12,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 38, height: 38,
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 6)]),
                              child: const Icon(Icons.arrow_back_ios_new,
                                  size: 16, color: Colors.black87),
                            ),
                          ),
                        ),
                        // Cart button top right
                        Positioned(
                          top: 12, right: 12,
                          child: GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) =>
                                    CartScreen(onNavigate: widget.onNavigate))),
                            child: Container(
                              width: 38, height: 38,
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 6)]),
                              child: Stack(children: [
                                const Center(child: Icon(Icons.shopping_cart_outlined,
                                    size: 20, color: Colors.black87)),
                                if (_cartCount > 0)
                                  Positioned(
                                    right: 4, top: 4,
                                    child: Container(
                                      width: 14, height: 14,
                                      decoration: const BoxDecoration(
                                          color: Color(0xFFF5A623),
                                          shape: BoxShape.circle),
                                      child: Center(
                                        child: Text('$_cartCount',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ),
                              ]),
                            ),
                          ),
                        ),
                        // Heart button
                        Positioned(
                          bottom: 12, right: 12,
                          child: HeartButton(
                              productId: p.id,
                              productName: p.name,
                              size: 20),
                        ),
                        // Price tag
                        Positioned(
                          bottom: 12, left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5A623),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text('₱${p.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ),
                        ),
                        // Out of stock badge
                        if (p.outOfStock)
                          Positioned(
                            top: 12, left: 58,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                  color: Colors.red.shade500,
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Text('Out of Stock',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                      ],
                    ),

                    // ── Product details
                    Padding(
                      padding: EdgeInsets.all(sw * 0.05),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Text(p.name,
                              style: TextStyle(
                                  fontSize: sw * 0.048,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFF5A623))),
                          SizedBox(height: sw * 0.02),

                          // Rating + discount row
                          Row(children: [
                            Row(children: List.generate(5, (i) => Icon(
                              i < p.rating.floor()
                                  ? Icons.star
                                  : (i < p.rating ? Icons.star_half : Icons.star_border),
                              color: const Color(0xFFF5A623),
                              size: sw * 0.04,
                            ))),
                            SizedBox(width: sw * 0.02),
                            Text('${p.rating}',
                                style: TextStyle(
                                    fontSize: sw * 0.033,
                                    fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                  '${_discount.toStringAsFixed(0)}% OFF',
                                  style: TextStyle(
                                      color: Colors.green.shade700,
                                      fontSize: sw * 0.028,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ]),
                          SizedBox(height: sw * 0.015),

                          // Original price
                          Row(children: [
                            Text(
                              '₱${p.originalPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: sw * 0.032,
                                  decoration: TextDecoration.lineThrough),
                            ),
                            SizedBox(width: sw * 0.02),
                            Text('You save ₱${(p.originalPrice - p.price).toStringAsFixed(2)}',
                                style: TextStyle(
                                    color: Colors.green.shade600,
                                    fontSize: sw * 0.028,
                                    fontWeight: FontWeight.w500)),
                          ]),
                          SizedBox(height: sw * 0.04),

                          // Description
                          Text('About this product',
                              style: TextStyle(
                                  fontSize: sw * 0.038,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: sw * 0.015),
                          Text(
                            _getDescription(p),
                            style: TextStyle(
                                fontSize: sw * 0.032,
                                color: Colors.grey.shade700,
                                height: 1.6),
                          ),
                          SizedBox(height: sw * 0.04),

                          // Category tag
                          Row(children: [
                            _InfoChip(label: p.category,
                                icon: Icons.category_outlined),
                            SizedBox(width: sw * 0.02),
                            _InfoChip(label: p.section == 'deals'
                                ? 'Deal' : p.section == 'newArrivals'
                                ? 'New Arrival' : 'Top Selling',
                                icon: Icons.local_offer_outlined),
                          ]),

                          SizedBox(height: sw * 0.06),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom bar: price + quantity + add to cart
            Container(
              padding: EdgeInsets.fromLTRB(
                  sw * 0.05, sw * 0.03, sw * 0.05, sw * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -3))],
              ),
              child: Row(children: [
                // Price display
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Total Price',
                      style: TextStyle(
                          fontSize: sw * 0.028, color: Colors.grey)),
                  Text('₱${_totalPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontSize: sw * 0.045,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFF5A623))),
                ]),
                const Spacer(),

                // Quantity controls
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade200),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    GestureDetector(
                      onTap: () {
                        if (_quantity > 1) setState(() => _quantity--);
                      },
                      child: Container(
                        width: sw * 0.09,
                        height: sw * 0.09,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF5A623),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(11),
                            bottomLeft: Radius.circular(11),
                          ),
                        ),
                        child: const Icon(Icons.remove,
                            color: Colors.white, size: 18),
                      ),
                    ),
                    SizedBox(
                      width: sw * 0.1,
                      child: Text('$_quantity',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: sw * 0.038,
                              fontWeight: FontWeight.bold)),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _quantity++),
                      child: Container(
                        width: sw * 0.09,
                        height: sw * 0.09,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF5A623),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(11),
                            bottomRight: Radius.circular(11),
                          ),
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ]),
                ),
                SizedBox(width: sw * 0.03),

                // Add to cart button
                GestureDetector(
                  onTap: p.outOfStock ? null : _addToCart,
                  child: Container(
                    width: sw * 0.12,
                    height: sw * 0.12,
                    decoration: BoxDecoration(
                      color: p.outOfStock
                          ? Colors.grey.shade300
                          : const Color(0xFFF5A623),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: p.outOfStock ? [] : [
                        BoxShadow(
                            color: const Color(0xFFF5A623).withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3))
                      ],
                    ),
                    child: _addingToCart
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.shopping_cart,
                            color: Colors.white, size: 24),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  String _getDescription(Product p) {
    final descriptions = {
      'Grooming': '${p.name} is a premium grooming product designed specifically for pets. '
          'Made with high-quality, pet-safe ingredients that are gentle on your pet\'s skin and coat. '
          'Regular use helps maintain a healthy, shiny coat and reduces shedding. '
          'Suitable for all breeds and coat types, making grooming sessions enjoyable for both pet and owner.',

      'Food': '${p.name} is a nutritionally balanced pet food crafted with premium ingredients. '
          'Each serving provides essential vitamins, minerals, and proteins to support your pet\'s overall health. '
          'Free from artificial preservatives and fillers. '
          'Specially formulated to support digestive health and maintain optimal body weight.',

      'Accessories': '${p.name} is a high-quality pet accessory built to last. '
          'Designed with your pet\'s comfort and safety in mind, featuring durable materials and thoughtful construction. '
          'Easy to clean and maintain. '
          'A perfect addition to your pet\'s lifestyle, combining functionality with style.',

      'Medicine': '${p.name} is a veterinarian-recommended health product for your pet. '
          'Formulated with carefully selected natural ingredients to support your pet\'s wellbeing. '
          'Helps maintain optimal health and prevent common pet ailments. '
          'Always consult your veterinarian before starting any new supplement regimen.',

      'Pet Bird': '${p.name} is specially designed for your feathered companions. '
          'Created with bird-safe materials and thoughtful design to enhance your bird\'s quality of life. '
          'Stimulates natural behaviors and promotes mental and physical health. '
          'Easy to set up and maintain, suitable for a variety of bird species.',
    };
    return descriptions[p.category] ??
        '${p.name} is a premium pet product designed to enhance your pet\'s life. '
        'Made with quality materials and tested for safety. '
        'A must-have for every pet owner who wants the best for their companion.';
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _InfoChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF5A623).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF5A623).withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: const Color(0xFFF5A623)),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFF5A623),
                fontWeight: FontWeight.w500)),
      ]),
    );
  }
}