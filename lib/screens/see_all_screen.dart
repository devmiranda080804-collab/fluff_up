import 'package:flutter/material.dart';
import '../data/products_data.dart';
import '../widgets/heart_button.dart';
import 'doctor_chat_screen.dart';
import 'product_detail_screen.dart';

class SeeAllScreen extends StatefulWidget {
  final String title;
  final String? section;
  final String? category;
  final List<Consultant>? consultants;
  final bool showCategories;
  final Function(int)? onNavigate;

  const SeeAllScreen({
    super.key,
    required this.title,
    this.section,
    this.category,
    this.consultants,
    this.showCategories = false,
    this.onNavigate,
  });

  @override
  State<SeeAllScreen> createState() => _SeeAllScreenState();
}

class _SeeAllScreenState extends State<SeeAllScreen> {
  String _search = '';
  String? _selectedCategory;

  List<Product> get _filteredProducts {
    List<Product> list = allProducts.where((p) {
      if (widget.section != null) return p.section == widget.section;
      if (widget.category != null) return p.category == widget.category;
      if (_selectedCategory != null) return p.category == _selectedCategory;
      return true;
    }).toList();

    if (_search.isNotEmpty) {
      list = list.where((p) => p.name.toLowerCase().contains(_search.toLowerCase())).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final isConsultant = widget.consultants != null;
    final isCategories = widget.showCategories;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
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
            child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFFF5A623), size: 16),
          ),
        ),
        title: Text(widget.title, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        bottom: (isConsultant || isCategories) ? null : PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: EdgeInsets.fromLTRB(sw * 0.04, 0, sw * 0.04, 10),
            child: Container(
              height: 40,
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 18),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),
        ),
      ),
      body: isCategories
          ? _buildCategoriesPage(sw)
          : isConsultant
              ? _buildConsultants(sw)
              : _buildProducts(sw),
    );
  }

  // ── TRENDING CATEGORIES PAGE ───────────────────────────────────────────────
  Widget _buildCategoriesPage(double sw) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category grid
          Padding(
            padding: EdgeInsets.all(sw * 0.04),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.9,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final cat = categories[i];
                final isSelected = _selectedCategory == cat['label'];
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedCategory = isSelected ? null : cat['label'] as String;
                  }),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFF5A623) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)],
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        width: sw * 0.13, height: sw * 0.13,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white.withOpacity(0.25) : cat['color'] as Color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(cat['icon'] as IconData,
                            color: isSelected ? Colors.white : const Color(0xFFF5A623), size: sw * 0.065),
                      ),
                      const SizedBox(height: 6),
                      Text(cat['label'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: sw * 0.028,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : Colors.black87)),
                    ]),
                  ),
                );
              },
            ),
          ),

          // Products filtered by selected category
          if (_selectedCategory != null) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
              child: Text('$_selectedCategory Products',
                  style: TextStyle(fontSize: sw * 0.04, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.all(sw * 0.04),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: sw * 0.03,
                mainAxisSpacing: sw * 0.03,
              ),
              itemCount: _filteredProducts.length,
              itemBuilder: (_, i) => _ProductCard(product: _filteredProducts[i], sw: sw, onNavigate: widget.onNavigate),
            ),
            if (_filteredProducts.isEmpty)
              Padding(
                padding: EdgeInsets.all(sw * 0.1),
                child: Center(
                  child: Column(children: [
                    Icon(Icons.inbox_outlined, size: 50, color: Colors.grey.shade300),
                    const SizedBox(height: 8),
                    Text('No products in $_selectedCategory yet',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                  ]),
                ),
              ),
          ] else ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
              child: Text('Tap a category to see products',
                  style: TextStyle(fontSize: sw * 0.033, color: Colors.grey.shade400)),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  // ── PRODUCTS GRID ──────────────────────────────────────────────────────────
  Widget _buildProducts(double sw) {
    final products = _filteredProducts;
    if (products.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text('No products found', style: TextStyle(color: Colors.grey, fontSize: 15)),
        ]),
      );
    }
    return GridView.builder(
      padding: EdgeInsets.all(sw * 0.04),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: sw * 0.03,
        mainAxisSpacing: sw * 0.03,
      ),
      itemCount: products.length,
      itemBuilder: (_, i) => _ProductCard(product: products[i], sw: sw, onNavigate: widget.onNavigate),
    );
  }

  // ── CONSULTANTS LIST ───────────────────────────────────────────────────────
  Widget _buildConsultants(double sw) {
    final list = widget.consultants!;
    return ListView.builder(
      padding: EdgeInsets.all(sw * 0.04),
      itemCount: list.length,
      itemBuilder: (_, i) => _ConsultantCard(consultant: list[i], sw: sw, onNavigate: widget.onNavigate),
    );
  }
}

// ── PRODUCT CARD ──────────────────────────────────────────────────────────────
class _ProductCard extends StatelessWidget {
  final Product product;
  final double sw;
  final Function(int)? onNavigate;
  const _ProductCard({required this.product, required this.sw, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product, onNavigate: onNavigate),
      )),
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          Container(
            height: sw * 0.28,
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: const BorderRadius.vertical(top: Radius.circular(14))),
            child: Center(child: Icon(product.icon, size: sw * 0.12, color: product.iconColor.withOpacity(0.6))),
          ),
          Positioned(top: 6, left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: const Color(0xFFF5A623), borderRadius: BorderRadius.circular(5)),
              child: Text(product.discount, style: TextStyle(color: Colors.white, fontSize: sw * 0.021, fontWeight: FontWeight.bold)),
            )),
          if (product.outOfStock) Positioned(bottom: 6, left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.circular(5)),
              child: Text('Out of Stock', style: TextStyle(color: Colors.white, fontSize: sw * 0.02, fontWeight: FontWeight.bold)),
            )),
          Positioned(top: 6, right: 6,
            child: HeartButton(productId: product.id, productName: product.name, size: 13)),
        ]),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name, maxLines: 2,
                style: TextStyle(fontSize: sw * 0.03, fontWeight: FontWeight.w600, height: 1.3)),
            const SizedBox(height: 3),
            Row(children: [const Icon(Icons.star, color: Color(0xFFF5A623), size: 11),
              Text(' ${product.rating}', style: TextStyle(fontSize: sw * 0.027, color: Colors.grey))]),
            const SizedBox(height: 5),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('\$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: sw * 0.032, fontWeight: FontWeight.bold, color: const Color(0xFFF5A623))),
                Text('\$${product.originalPrice.toStringAsFixed(0)}',
                    style: TextStyle(fontSize: sw * 0.025, color: Colors.grey, decoration: TextDecoration.lineThrough)),
              ]),
              if (!product.outOfStock)
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(color: Color(0xFFF5A623), shape: BoxShape.circle),
                  child: Icon(Icons.add, color: Colors.white, size: sw * 0.03),
                ),
            ]),
          ]),
        ),
      ]),
    ),
    );
  }
}
class _ConsultantCard extends StatelessWidget {
  final Consultant consultant;
  final double sw;
  final Function(int)? onNavigate;
  const _ConsultantCard({required this.consultant, required this.sw, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => DoctorChatScreen(consultant: consultant, onNavigate: onNavigate),
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          CircleAvatar(
            radius: sw * 0.07,
            backgroundColor: const Color(0xFFF5A623).withOpacity(0.15),
            child: Icon(Icons.person, size: sw * 0.08, color: const Color(0xFFF5A623)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(consultant.name, style: TextStyle(fontSize: sw * 0.038, fontWeight: FontWeight.bold)),
              Text(consultant.role, style: TextStyle(fontSize: sw * 0.03, color: Colors.grey.shade500)),
              const SizedBox(height: 4),
              Text(consultant.description, maxLines: 2,
                  style: TextStyle(fontSize: sw * 0.028, color: Colors.grey.shade600, height: 1.4)),
              const SizedBox(height: 5),
              Row(children: [
                const Icon(Icons.star, color: Color(0xFFF5A623), size: 13),
                Text(' ${consultant.rating}', style: TextStyle(fontSize: sw * 0.028, color: Colors.grey)),
                const SizedBox(width: 10),
                Icon(Icons.work_outline, size: 13, color: Colors.grey.shade400),
                Text(' ${consultant.experience}', style: TextStyle(fontSize: sw * 0.028, color: Colors.grey)),
              ]),
            ]),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFFF5A623), borderRadius: BorderRadius.circular(20)),
            child: Text('Chat', style: TextStyle(color: Colors.white, fontSize: sw * 0.028, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }
}