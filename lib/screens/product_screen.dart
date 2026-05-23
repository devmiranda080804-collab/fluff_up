import 'package:fluff_up/services/connectivity_service.dart';
import 'package:flutter/material.dart';
import '../data/products_data.dart';
import '../services/db_service.dart';
import '../widgets/heart_button.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import '../services/cart_service.dart';
import 'doctor_chat_screen.dart';

class ProductScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  const ProductScreen({super.key, this.onNavigate});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  String _selectedCategory = 'All';
  String _search = '';
  String _sortBy = 'Default';
  int _cartCount = 0;
  String _username = '';

  final List<String> _categoryTabs = [
    'All', 'Grooming', 'Food', 'Accessories', 'Medicine', 'Pet Bird',
  ];
  final List<String> _sortOptions = [
    'Default', 'Price: Low to High', 'Price: High to Low', 'Rating'
  ];

  @override
  void initState() {
    super.initState();
    _loadCartCount();
    _loadUser();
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

  Future<void> _loadUser() async {
    final user = await DbService.getCurrentUser();
    if (user != null && mounted) {
      setState(() => _username = user['username'] as String? ?? '');
    }
  }

  List<Product> get _filtered {
    // Always work on a fresh copy to avoid mutating allProducts
    List<Product> list = List<Product>.from(allProducts);
    if (_selectedCategory != 'All') {
      list = list.where((p) => p.category == _selectedCategory).toList();
    }
    if (_search.isNotEmpty) {
      list = list
          .where((p) => p.name.toLowerCase().contains(_search.toLowerCase()))
          .toList();
    }
    switch (_sortBy) {
      case 'Price: Low to High':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      default:
        // Default — keep original order, no sort needed
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      drawer: AppDrawer(
          username: _username,
          onNavigate: widget.onNavigate,
          context: context),
      body: SafeArea(
        child: Column(children: [
          // ── Top bar
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(
                horizontal: sw * 0.04, vertical: 10),
            child: Row(children: [
              Builder(builder: (ctx) => GestureDetector(
                onTap: () => Scaffold.of(ctx).openDrawer(),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.menu,
                      color: Colors.black87, size: 22),
                ),
              )),
              SizedBox(width: sw * 0.03),
              Text('Products',
                  style: TextStyle(
                      fontSize: sw * 0.045,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
              const Spacer(),
              Stack(children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                      minWidth: 36, minHeight: 36),
                  icon: const Icon(Icons.shopping_cart_outlined,
                      color: Colors.black87, size: 22),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              CartScreen(onNavigate: widget.onNavigate))),
                ),
                if (_cartCount > 0)
                  // Find this pattern and replace:
                      Positioned(
                        right: 0, top: 0,
                        child: Container(
                          // OLD — too small for 2 digit numbers:
                          width: 15, height: 15,

                          // NEW — auto-size based on content:
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          decoration: const BoxDecoration(
                              color: Color(0xFFF5A623), shape: BoxShape.circle),
                          child: Center(
                            child: Text(
                              _cartCount > 99 ? '99+' : '$_cartCount',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
              ]),
            ]),
          ),

          // ── Search + Sort
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(sw * 0.04, 0, sw * 0.04, 10),
            child: Row(children: [
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    style: TextStyle(fontSize: sw * 0.033),
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: sw * 0.033),
                      prefixIcon: const Icon(Icons.search,
                          color: Colors.grey, size: 18),
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              SizedBox(width: sw * 0.02),
              // Sort button — fixed: uses StatefulBuilder so sheet
              // state updates correctly
              GestureDetector(
                onTap: () => _showSortSheet(context, sw),
                child: Container(
                  height: 42, width: 42,
                  decoration: BoxDecoration(
                    color: _sortBy != 'Default'
                        ? const Color(0xFFF5A623).withOpacity(0.2)
                        : const Color(0xFFF5A623).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.sort,
                      color: Color(0xFFF5A623), size: 22),
                ),
              ),
            ]),
          ),

          // ── Category tabs
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(bottom: sw * 0.02),
            child: SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    EdgeInsets.symmetric(horizontal: sw * 0.04),
                itemCount: _categoryTabs.length,
                itemBuilder: (_, i) {
                  final cat = _categoryTabs[i];
                  final selected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(right: sw * 0.025),
                      padding: EdgeInsets.symmetric(
                          horizontal: sw * 0.04, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFFF5A623)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(cat,
                          style: TextStyle(
                              fontSize: sw * 0.029,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : Colors.grey.shade600)),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 1),

          // ── Products grid
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                      Icon(Icons.search_off,
                          size: 60, color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      Text('No products found',
                          style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 15)),
                    ]))
                : GridView.builder(
                    padding: EdgeInsets.all(sw * 0.04),
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: sw * 0.03,
                      mainAxisSpacing: sw * 0.03,
                    ),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => _ProductTile(
                          product: _filtered[i],
                          sw: sw,
                          onNavigate: widget.onNavigate,
                        ),
                  ),
          ),
        ]),
      ),
    );
  }

  // Fixed sort sheet — uses StatefulBuilder so checkmarks update live
  void _showSortSheet(BuildContext context, double sw) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Container(
          padding: EdgeInsets.all(sw * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              SizedBox(height: sw * 0.04),
              Text('Sort By',
                  style: TextStyle(
                      fontSize: sw * 0.042,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: sw * 0.03),
              ..._sortOptions.map((opt) => ListTile(
                    title: Text(opt,
                        style: TextStyle(fontSize: sw * 0.033)),
                    trailing: _sortBy == opt
                        ? const Icon(Icons.check_circle,
                            color: Color(0xFFF5A623))
                        : Icon(Icons.circle_outlined,
                            color: Colors.grey.shade300),
                    onTap: () {
                      // Update both the sheet state and the screen state
                      setSheetState(() {});
                      setState(() => _sortBy = opt);
                      Navigator.pop(context);
                    },
                  )),
              SizedBox(height: sw * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;
  final double sw;
  final Function(int)? onNavigate;
  const _ProductTile(
      {required this.product, required this.sw, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final p = product;
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  ProductDetailScreen(product: p, onNavigate: onNavigate))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            Container(
              height: sw * 0.3,
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14))),
              child: Center(
                  child: Icon(p.icon,
                      size: sw * 0.13,
                      color: p.iconColor.withOpacity(0.6))),
            ),
            Positioned(
              top: 6, left: 6,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(p.discount,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: sw * 0.022,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            if (p.outOfStock)
              Positioned(
                bottom: 6, left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(5)),
                  child: Text('Out of Stock',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: sw * 0.02,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            Positioned(
                top: 6,
                right: 6,
                child: HeartButton(
                    productId: p.id, productName: p.name, size: 13)),
          ]),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(p.name,
                  maxLines: 2,
                  style: TextStyle(
                      fontSize: sw * 0.03,
                      fontWeight: FontWeight.w600,
                      height: 1.3)),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.star, color: Color(0xFFF5A623), size: 11),
                Text(' ${p.rating}',
                    style: TextStyle(
                        fontSize: sw * 0.027, color: Colors.grey)),
              ]),
              const SizedBox(height: 5),
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('₱${p.price.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontSize: sw * 0.032,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFF5A623))),
                  Text('₱${p.originalPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                          fontSize: sw * 0.025,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough)),
                ]),
                if (!p.outOfStock)
                  GestureDetector(
                    // Replace every addToCart onTap with this pattern:
                    onTap: () async {
                      // Check offline first
                      final isOnline = await ConnectivityService.isOnline();
                      if (!isOnline) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Row(children: [
                              Icon(Icons.wifi_off, color: Colors.white, size: 16),
                              SizedBox(width: 8),
                              Text('Cannot add to cart while offline'),
                            ]),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }

                      // Online — add to cart normally
                      await CartService.addToCart(p); // or product
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('${p.name} added to cart!'),
                          backgroundColor: const Color(0xFFF5A623),
                          duration: const Duration(seconds: 2),
                        ));
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                          color: Color(0xFFF5A623),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.add,
                          color: Colors.white, size: 14),
                    ),
                  ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}