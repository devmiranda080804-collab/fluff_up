import 'package:flutter/material.dart';
import '../data/products_data.dart';
import '../services/favorites_service.dart';
import '../services/cart_service.dart';
import '../services/db_service.dart';
import 'product_detail_screen.dart';
import 'doctor_chat_screen.dart';
import '../services/connectivity_service.dart';

class FavoriteScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  const FavoriteScreen({super.key, this.onNavigate});

  @override
  State<FavoriteScreen> createState() => FavoriteScreenState();
}

class FavoriteScreenState extends State<FavoriteScreen> {
  List<Product> _favorites = [];
  bool _loading = true;
  String _username = '';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadUser();
    FavoritesService.changeNotifier.addListener(_loadFavorites);
  }

  @override
  void dispose() {
    FavoritesService.changeNotifier.removeListener(_loadFavorites);
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await DbService.getCurrentUser();
    if (user != null && mounted) {
      setState(() => _username = user['username'] as String? ?? '');
    }
  }

  Future<void> refresh() async {
    setState(() => _loading = true);
    final favs = await FavoritesService.getFavoriteProducts();
    if (mounted) setState(() { _favorites = favs; _loading = false; });
  }

  Future<void> _loadFavorites() async {
    final favs = await FavoritesService.getFavoriteProducts();
    if (mounted) setState(() { _favorites = favs; _loading = false; });
  }

  Future<void> _removeFavorite(Product product) async {
    await FavoritesService.toggleFavorite(product.id);
    setState(() => _favorites.removeWhere((p) => p.id == product.id));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} removed from favorites'),
        backgroundColor: Colors.grey.shade700,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Undo',
          textColor: const Color(0xFFF5A623),
          onPressed: () async {
            await FavoritesService.toggleFavorite(product.id);
            _loadFavorites();
          },
        ),
      ),
    );
  }

  Future<void> _addToCart(Product product) async {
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

  // Add to cart normally
  await CartService.addToCart(product);

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${product.name} added to cart!'),
      backgroundColor: const Color(0xFFF5A623),
      duration: const Duration(seconds: 2),
    ),
  );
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => GestureDetector(
            onTap: () => Scaffold.of(ctx).openDrawer(),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.menu, color: Colors.black87, size: 22),
            ),
          ),
        ),
        title: Text('My Favorites',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.045)),
        actions: [
          if (_favorites.isNotEmpty)
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    title: const Text('Clear All?'),
                    content:
                        const Text('Remove all items from favorites?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel')),
                      TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Clear',
                              style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) {
                  await FavoritesService.clearAll();
                  if (mounted) setState(() => _favorites = []);
                }
              },
              child: const Text('Clear All',
                  style: TextStyle(color: Colors.red, fontSize: 13)),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF5A623)))
          : _favorites.isEmpty
              ? _buildEmpty(sw)
              : _buildGrid(sw),
    );
  }

  Widget _buildEmpty(double sw) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.favorite_border,
            size: sw * 0.2, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        Text('No favorites yet',
            style: TextStyle(
                fontSize: sw * 0.045,
                fontWeight: FontWeight.bold,
                color: Colors.black54)),
        const SizedBox(height: 8),
        Text('Tap the ♥ on any product to save it here',
            style: TextStyle(
                fontSize: sw * 0.032, color: Colors.grey.shade400)),
      ]),
    );
  }

  Widget _buildGrid(double sw) {
    return GridView.builder(
      padding: EdgeInsets.all(sw * 0.04),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: sw * 0.03,
        mainAxisSpacing: sw * 0.03,
      ),
      itemCount: _favorites.length,
      itemBuilder: (_, i) => _FavCard(
        product: _favorites[i],
        sw: sw,
        onRemove: () => _removeFavorite(_favorites[i]),
        onAddToCart: () => _addToCart(_favorites[i]),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(
                product: _favorites[i], onNavigate: widget.onNavigate),
          ),
        ),
      ),
    );
  }
}

// ── FAV CARD ──────────────────────────────────────────────────────────────────
class _FavCard extends StatelessWidget {
  final Product product;
  final double sw;
  final VoidCallback onRemove;
  final VoidCallback onAddToCart;
  final VoidCallback onTap;

  const _FavCard({
    required this.product,
    required this.sw,
    required this.onRemove,
    required this.onAddToCart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
              height: sw * 0.28,
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14))),
              child: Center(
                  child: Icon(product.icon,
                      size: sw * 0.12,
                      color: product.iconColor.withOpacity(0.6))),
            ),
            Positioned(
              top: 6, left: 6,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(product.discount,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: sw * 0.021,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            // Red heart — tap to remove from favorites
            Positioned(
              top: 6, right: 6,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 30, height: 30,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.favorite, size: 15, color: Colors.red),
                ),
              ),
            ),
            if (product.outOfStock)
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
          ]),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(product.name,
                  maxLines: 2,
                  style: TextStyle(
                      fontSize: sw * 0.03,
                      fontWeight: FontWeight.w600,
                      height: 1.3)),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.star, color: Color(0xFFF5A623), size: 11),
                Text(' ${product.rating}',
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
                  Text('₱${product.price.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontSize: sw * 0.032,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFF5A623))),
                  Text('₱${product.originalPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                          fontSize: sw * 0.025,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough)),
                ]),
                if (!product.outOfStock)
                  GestureDetector(
                    onTap: onAddToCart,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                          color: Color(0xFFF5A623), shape: BoxShape.circle),
                      child: Icon(Icons.add,
                          color: Colors.white, size: sw * 0.03),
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