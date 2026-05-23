import 'package:fluff_up/screens/favorites_screen.dart';
import 'package:flutter/material.dart';
import '../data/products_data.dart';
import '../services/db_service.dart';
import '../services/cart_service.dart';
import '../services/connectivity_service.dart';
import '../widgets/heart_button.dart';
import 'see_all_screen.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'product_screen.dart';
import 'doctor_chat_screen.dart';
import 'profile_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _username = '';
  final _favKey = GlobalKey<FavoriteScreenState>();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await DbService.getCurrentUser();
    if (user != null && mounted) {
      setState(() => _username = user['username'] as String? ?? '');
    }
  }

  void _navigateTo(int index) {
    setState(() => _currentIndex = index);
    if (index == 2) _favKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(
          username: _username, onNavigate: _navigateTo, context: context),
      backgroundColor: Colors.grey.shade50,
      body: IndexedStack(
  index: _currentIndex,
  children: [
    _HomePage(username: _username, onNavigate: _navigateTo),
    ProductScreen(onNavigate: _navigateTo),
    FavoriteScreen(key: _favKey, onNavigate: _navigateTo),
    ProfileScreen(onNavigate: _navigateTo),
  ],
),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          setState(() => _currentIndex = i);
          if (i == 2) _favKey.currentState?.refresh();
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFF5A623),
        unselectedItemColor: Colors.black87,
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle:
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        elevation: 8,
                items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home'),

          BottomNavigationBarItem(
              icon: _CircleLetterIcon(letter: 'P', active: false),
              activeIcon: _CircleLetterIcon(letter: 'P', active: true),
              label: 'Product'),

          const BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_border),
              activeIcon: Icon(Icons.bookmark),
              label: 'Favorite'),

          const BottomNavigationBarItem(
              icon: Icon(Icons.account_circle_outlined),
              activeIcon: Icon(Icons.account_circle),
              label: 'Profile'),
        ],
      ),
    );
  }
}

class _CircleLetterIcon extends StatelessWidget {
  final String letter;
  final bool active;
  const _CircleLetterIcon({required this.letter, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26, height: 26,
      decoration: BoxDecoration(
          color: active ? const Color(0xFFF5A623) : Colors.black87,
          shape: BoxShape.circle),
      child: Center(
        child: Text(letter,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ── HOME PAGE ─────────────────────────────────────────────────────────────────
class _HomePage extends StatefulWidget {
  final String username;
  final Function(int) onNavigate;
  const _HomePage({required this.username, required this.onNavigate});

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;
  int _cartCount = 0;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _loadCartCount();
    _checkConnectivity();
    CartService.cartNotifier.addListener(_loadCartCount);
    // Listen for connectivity changes in real-time
    ConnectivityService.statusStream.listen((online) {
      if (mounted) setState(() => _isOnline = online);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    CartService.cartNotifier.removeListener(_loadCartCount);
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    final online = await ConnectivityService.isOnline();
    if (mounted) setState(() => _isOnline = online);
  }

  Future<void> _loadCartCount() async {
    final count = await CartService.getCartCount();
    if (mounted) setState(() => _cartCount = count);
  }

  List<Product> get _searchResults {
    if (_searchQuery.isEmpty) return [];
    return allProducts
        .where((p) =>
            p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _goSeeAll({
    String? title,
    String? section,
    String? category,
    List<Consultant>? consultants,
    bool showCategories = false,
  }) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SeeAllScreen(
            title: title ?? '',
            section: section,
            category: category,
            consultants: consultants,
            showCategories: showCategories,
            onNavigate: widget.onNavigate,
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Column(children: [

        // ── Offline banner ─────────────────────────────────────────────────
        if (!_isOnline)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.red.shade400,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off, color: Colors.white, size: 14),
                SizedBox(width: 6),
                Text('You are offline — browsing only',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),

        // ── Top Bar ────────────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(
              horizontal: sw * 0.04, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Builder(
                  builder: (ctx) => GestureDetector(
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
              const SizedBox(width: 10),
              const Icon(Icons.location_on,
                  color: Color(0xFFF5A623), size: 16),
              const SizedBox(width: 3),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('Home',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: sw * 0.033)),
                  Text('123 Pet Street',
                      style: TextStyle(
                          fontSize: sw * 0.027,
                          color: Colors.grey.shade500)),
                ]),
              ),
              const Spacer(),
              // Cart icon
              SizedBox(
                width: 38, height: 38,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => CartScreen(
                                    onNavigate: widget.onNavigate))),
                        child: const Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.black87,
                            size: 24),
                      ),
                    ),
                    if (_cartCount > 0)
                      Positioned(
                        right: 0, top: 0,
                        child: Container(
                          width: 15, height: 15,
                          decoration: const BoxDecoration(
                              color: Color(0xFFF5A623),
                              shape: BoxShape.circle),
                          child: Center(
                            child: Text('$_cartCount',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Search Bar ─────────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(sw * 0.04, 0, sw * 0.04, 10),
          child: Container(
            height: 42,
            decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12)),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() {
                _searchQuery = v;
                _isSearching = v.isNotEmpty;
              }),
              style: TextStyle(fontSize: sw * 0.033),
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: TextStyle(
                    color: Colors.grey.shade400, fontSize: sw * 0.033),
                prefixIcon: const Icon(Icons.search,
                    color: Colors.grey, size: 18),
                suffixIcon: _isSearching
                    ? IconButton(
                        icon: const Icon(Icons.close,
                            color: Colors.grey, size: 16),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {
                            _searchQuery = '';
                            _isSearching = false;
                          });
                        })
                    : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        Expanded(
            child: _isSearching
                ? _buildSearchResults(sw)
                : _buildHomeContent(sw)),
      ]),
    );
  }

  Widget _buildSearchResults(double sw) {
    final results = _searchResults;
    if (results.isEmpty) {
      return Center(
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
            Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('No results for "$_searchQuery"',
                style: const TextStyle(color: Colors.grey)),
          ]));
    }
    return GridView.builder(
      padding: EdgeInsets.all(sw * 0.04),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: sw * 0.03,
        mainAxisSpacing: sw * 0.03,
      ),
      itemCount: results.length,
      itemBuilder: (_, i) => _buildProductCard(results[i], sw),
    );
  }

  Widget _buildHomeContent(double sw) {
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 12),

        // ── Banner ─────────────────────────────────────────────────────────
        Padding(
          padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
          child: Container(
            height: sw * 0.33,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFFF5A623), Color(0xFFFFCA6C)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: sw * 0.04, vertical: sw * 0.025),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Up to 25% Off',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: sw * 0.026,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 3),
                      Text('Premium\nPet Grooming',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: sw * 0.04,
                              fontWeight: FontWeight.bold,
                              height: 1.2)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('Shop Now',
                            style: TextStyle(
                                color: const Color(0xFFF5A623),
                                fontSize: sw * 0.026,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: sw * 0.03),
                child: Icon(Icons.pets,
                    size: sw * 0.17,
                    color: Colors.white.withOpacity(0.8)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 20),

        // ── Trending Categories ────────────────────────────────────────────
        _SectionHeader(
            title: 'Trending Categories',
            onSeeAll: () => _goSeeAll(
                title: 'Trending Categories', showCategories: true)),
        const SizedBox(height: 10),
        SizedBox(
          height: sw * 0.28,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final raw = categories[i];
              final label = (raw['label'] as String)
                  .replaceAll('Pet Bird', 'Pet Bed');
              final cat = {...raw, 'label': label};
              return GestureDetector(
                onTap: () =>
                    _goSeeAll(title: label, category: label),
                child: SizedBox(
                  width: sw * 0.19,
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                    Container(
                      width: sw * 0.14, height: sw * 0.14,
                      margin: EdgeInsets.only(right: sw * 0.03),
                      decoration: BoxDecoration(
                          color: cat['color'] as Color,
                          borderRadius: BorderRadius.circular(14)),
                      child: Icon(cat['icon'] as IconData,
                          color: const Color(0xFFF5A623),
                          size: sw * 0.07),
                    ),
                    const SizedBox(height: 5),
                    Padding(
                      padding: EdgeInsets.only(right: sw * 0.03),
                      child: Text(label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: sw * 0.026,
                              fontWeight: FontWeight.w500)),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // ── Deals of the Day ───────────────────────────────────────────────
        _SectionHeader(
            title: 'Deals of the Day',
            onSeeAll: () =>
                _goSeeAll(title: 'Deals of the Day', section: 'deals')),
        const SizedBox(height: 10),
        SizedBox(
          height: sw * 0.63,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
            children: allProducts
                .where((p) => p.section == 'deals')
                .take(4)
                .map((p) => _buildDealCard(p, sw))
                .toList(),
          ),
        ),
        const SizedBox(height: 20),

        // ── Top Selling ────────────────────────────────────────────────────
        _SectionHeader(
            title: 'Top Selling',
            onSeeAll: () => _goSeeAll(
                title: 'Top Selling', section: 'topSelling')),
        const SizedBox(height: 10),
        SizedBox(
          height: sw * 0.35,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
            children: allProducts
                .where((p) => p.section == 'topSelling')
                .take(4)
                .map((p) => _buildTopSellingCard(p, sw))
                .toList(),
          ),
        ),
        const SizedBox(height: 20),

        // ── New Arrivals ───────────────────────────────────────────────────
        _SectionHeader(
            title: 'New Arrivals',
            onSeeAll: () => _goSeeAll(
                title: 'New Arrivals', section: 'newArrivals')),
        const SizedBox(height: 10),
        SizedBox(
          height: sw * 0.52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
            children: allProducts
                .where((p) => p.section == 'newArrivals')
                .take(4)
                .map((p) => _buildNewArrivalCard(p, sw))
                .toList(),
          ),
        ),
        const SizedBox(height: 20),

        // ── Consultant ─────────────────────────────────────────────────────
        _SectionHeader(
            title: 'Consultant',
            onSeeAll: () => _goSeeAll(
                title: 'All Consultants',
                consultants: allConsultants)),
        const SizedBox(height: 10),
        SizedBox(
          height: sw * 0.46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
            children: allConsultants
                .take(4)
                .map((c) => _buildConsultantCard(c, sw))
                .toList(),
          ),
        ),
        const SizedBox(height: 28),
      ]),
    );
  }

  // ── CARDS ──────────────────────────────────────────────────────────────────

  Widget _buildProductCard(Product p, double sw) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
              product: p, onNavigate: widget.onNavigate))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Stack(children: [
            Container(
              height: sw * 0.3,
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14))),
              child: Center(child: Icon(p.icon,
                  size: sw * 0.13,
                  color: p.iconColor.withOpacity(0.6))),
            ),
            Positioned(top: 6, left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(p.discount,
                    style: TextStyle(color: Colors.white,
                        fontSize: sw * 0.022,
                        fontWeight: FontWeight.bold)),
              )),
            Positioned(top: 6, right: 6,
                child: HeartButton(
                    productId: p.id, productName: p.name, size: 14)),
          ]),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(p.name, maxLines: 2,
                  style: TextStyle(fontSize: sw * 0.03,
                      fontWeight: FontWeight.w600, height: 1.3)),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.star,
                    color: Color(0xFFF5A623), size: 11),
                Text(' ${p.rating}',
                    style: TextStyle(
                        fontSize: sw * 0.027, color: Colors.grey))
              ]),
              const SizedBox(height: 4),
              Text('₱${p.price.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontSize: sw * 0.032,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFF5A623))),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildDealCard(Product p, double sw) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
              product: p, onNavigate: widget.onNavigate))),
      child: Container(
        width: sw * 0.42,
        margin: EdgeInsets.only(right: sw * 0.03),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Stack(children: [
            Container(
              height: sw * 0.28,
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14))),
              child: Center(child: Icon(p.icon,
                  size: sw * 0.12,
                  color: p.iconColor.withOpacity(0.6))),
            ),
            Positioned(top: 6, left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(p.discount,
                    style: TextStyle(color: Colors.white,
                        fontSize: sw * 0.021,
                        fontWeight: FontWeight.bold)),
              )),
            Positioned(top: 6, right: 6,
                child: HeartButton(
                    productId: p.id, productName: p.name, size: 13)),
          ]),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(p.name, maxLines: 2,
                  style: TextStyle(fontSize: sw * 0.03,
                      fontWeight: FontWeight.w600, height: 1.3)),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.star,
                    color: Color(0xFFF5A623), size: 11),
                Text(' ${p.rating}',
                    style: TextStyle(
                        fontSize: sw * 0.027, color: Colors.grey))
              ]),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('₱${p.price.toStringAsFixed(0)}',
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
                GestureDetector(
                  onTap: () async {
                    final ok = await CartService.addToCart(p);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                        content: Text(ok
                            ? '${p.name} added to cart!'
                            : !_isOnline
                                ? 'No internet — cannot add to cart'
                                : 'Please log in first'),
                        backgroundColor: ok
                            ? const Color(0xFFF5A623)
                            : Colors.red,
                        duration: const Duration(seconds: 2),
                      ));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                        color: Color(0xFFF5A623),
                        shape: BoxShape.circle),
                    child: Icon(Icons.add,
                        color: Colors.white, size: sw * 0.035),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildTopSellingCard(Product p, double sw) {
    return Container(
      width: sw * 0.7,
      margin: EdgeInsets.only(right: sw * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                  product: p, onNavigate: widget.onNavigate))),
          child: Container(
            width: sw * 0.22,
            decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(14))),
            child: Center(child: Icon(p.icon,
                size: sw * 0.1,
                color: p.iconColor.withOpacity(0.6))),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(
                        product: p, onNavigate: widget.onNavigate))),
                child: Text(p.name, maxLines: 2,
                    style: TextStyle(fontSize: sw * 0.032,
                        fontWeight: FontWeight.w600, height: 1.3)),
              ),
              const SizedBox(height: 4),
              Row(children: List.generate(5, (i) => Icon(Icons.star,
                  color: i < p.rating.floor()
                      ? const Color(0xFFF5A623)
                      : Colors.grey.shade300,
                  size: sw * 0.028))),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Text('₱${p.price.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontSize: sw * 0.034,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFF5A623))),
                Row(children: [
                  HeartButton(
                      productId: p.id, productName: p.name, size: 13),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () async {
                      final ok = await CartService.addToCart(p);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                          content: Text(ok
                              ? '${p.name} added to cart!'
                              : !_isOnline
                                  ? 'No internet — cannot add to cart'
                                  : 'Please log in first'),
                          backgroundColor: ok
                              ? const Color(0xFFF5A623)
                              : Colors.red,
                          duration: const Duration(seconds: 2),
                        ));
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                          color: Color(0xFFF5A623),
                          shape: BoxShape.circle),
                      child: Icon(Icons.add,
                          color: Colors.white, size: sw * 0.033),
                    ),
                  ),
                ]),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildNewArrivalCard(Product p, double sw) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
              product: p, onNavigate: widget.onNavigate))),
      child: Container(
        width: sw * 0.38,
        margin: EdgeInsets.only(right: sw * 0.03),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Stack(children: [
            Container(
              height: sw * 0.25,
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14))),
              child: Center(child: Icon(p.icon,
                  size: sw * 0.11,
                  color: p.iconColor.withOpacity(0.6))),
            ),
            Positioned(top: 6, left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(p.discount,
                    style: TextStyle(color: Colors.white,
                        fontSize: sw * 0.021,
                        fontWeight: FontWeight.bold)),
              )),
            Positioned(top: 6, right: 6,
                child: HeartButton(
                    productId: p.id, productName: p.name, size: 13)),
          ]),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(p.name, maxLines: 2,
                  style: TextStyle(fontSize: sw * 0.03,
                      fontWeight: FontWeight.w600, height: 1.3)),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.star,
                    color: Color(0xFFF5A623), size: 11),
                Text(' ${p.rating}',
                    style: TextStyle(
                        fontSize: sw * 0.027, color: Colors.grey))
              ]),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Text('₱${p.price.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: sw * 0.03,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFF5A623))),
                GestureDetector(
                  onTap: () async {
                    final ok = await CartService.addToCart(p);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                        content: Text(ok
                            ? '${p.name} added to cart!'
                            : !_isOnline
                                ? 'No internet — cannot add to cart'
                                : 'Please log in first'),
                        backgroundColor: ok
                            ? const Color(0xFFF5A623)
                            : Colors.red,
                        duration: const Duration(seconds: 2),
                      ));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: Color(0xFFF5A623),
                        shape: BoxShape.circle),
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

  Widget _buildConsultantCard(Consultant c, double sw) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => DoctorChatScreen(
              consultant: c, onNavigate: widget.onNavigate))),
      child: Container(
        width: sw * 0.35,
        margin: EdgeInsets.only(right: sw * 0.03),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          Container(
            height: sw * 0.22,
            decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14))),
            child: Center(child: CircleAvatar(
              radius: sw * 0.07,
              backgroundColor:
                  const Color(0xFFF5A623).withOpacity(0.15),
              child: Icon(Icons.person,
                  size: sw * 0.08, color: const Color(0xFFF5A623)),
            )),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            child: Column(children: [
              Text(c.name,
                  style: TextStyle(
                      fontSize: sw * 0.03,
                      fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis, maxLines: 1),
              const SizedBox(height: 2),
              Text(c.role,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: sw * 0.024,
                      color: Colors.grey.shade500)),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                const Icon(Icons.star,
                    color: Color(0xFFF5A623), size: 12),
                Text(' ${c.rating}',
                    style: TextStyle(
                        fontSize: sw * 0.026, color: Colors.grey)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ── SECTION HEADER ─────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: sw * 0.04,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          GestureDetector(
            onTap: onSeeAll,
            child: Text('See All',
                style: TextStyle(
                    fontSize: sw * 0.033,
                    color: const Color(0xFFF5A623),
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final IconData icon;
  final String label;
  const _PlaceholderPage({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 64, color: const Color(0xFFF5A623)),
        const SizedBox(height: 16),
        Text(label,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black54)),
        const SizedBox(height: 8),
        Text('Coming soon...',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade400)),
      ]),
    );
  }
}