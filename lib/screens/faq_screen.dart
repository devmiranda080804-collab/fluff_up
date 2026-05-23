import 'package:flutter/material.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  int? _expanded;

  final List<Map<String, String>> _faqs = [
    {
      'q': 'What are the essential features of a Fluffup app?',
      'a': 'The Fluffup app industry is constantly changing and what Fluffup apps can do continues to evolve. Core features include product browsing, online ordering, vet consultations, appointment booking, and order tracking.',
    },
    {
      'q': 'Is there an Add-On category Option?',
      'a': 'Yes! You can find add-on accessories, supplements, and special care products in the Accessories and Medicine categories within the app.',
    },
    {
      'q': 'Explain the Functionality of Fluffup Delivery Applications.',
      'a': 'FluffUp connects pet owners with quality grooming products, consultants, and delivery services. You can browse, purchase, track orders, and chat with our pet care experts — all in one place.',
    },
    {
      'q': 'How does Fluffup app work?',
      'a': 'Simply register an account, browse our product catalog, add items to your cart, select your delivery address, choose a payment method, and place your order. You can track it in real time from Your Orders.',
    },
    {
      'q': 'Can I start Online Fluffup care delivery business using this app?',
      'a': 'FluffUp is designed for pet owners and care providers. For business partnerships and bulk orders, please reach out to us via the Help section.',
    },
    {
      'q': 'Is my payment information secure?',
      'a': 'Absolutely. All transactions are encrypted and we support multiple secure payment methods including GCash, Maya, and Credit/Debit cards through Stripe.',
    },
  ];

  List<Map<String, String>> get _filtered {
    if (_search.isEmpty) return _faqs;
    return _faqs.where((f) =>
        f['q']!.toLowerCase().contains(_search.toLowerCase()) ||
        f['a']!.toLowerCase().contains(_search.toLowerCase())).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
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
                borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.arrow_back_ios_new,
                color: Color(0xFFF5A623), size: 16),
          ),
        ),
        title: Text('FAQ',
            style: TextStyle(
                color: const Color(0xFFF5A623),
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.045)),
      ),
      body: Column(children: [
        // Search
        Padding(
          padding: EdgeInsets.all(sw * 0.04),
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(0.04), blurRadius: 6)],
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() { _search = v; _expanded = null; }),
              style: TextStyle(fontSize: sw * 0.033),
              decoration: InputDecoration(
                hintText: 'Type Name',
                hintStyle: TextStyle(
                    color: Colors.grey.shade400, fontSize: sw * 0.033),
                prefixIcon: const Icon(Icons.search,
                    color: Colors.grey, size: 20),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ),

        // FAQ list
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: sw * 0.04),
            itemCount: _filtered.length,
            itemBuilder: (_, i) {
              final faq = _filtered[i];
              final isOpen = _expanded == i;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isOpen
                        ? const Color(0xFFF5A623).withOpacity(0.4)
                        : Colors.grey.shade200,
                  ),
                ),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: false,
                    tilePadding: EdgeInsets.symmetric(
                        horizontal: sw * 0.04, vertical: sw * 0.01),
                    title: Text(faq['q']!,
                        style: TextStyle(
                            fontSize: sw * 0.031,
                            fontWeight: isOpen
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: Colors.black87)),
                    trailing: Icon(
                      isOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: isOpen
                          ? const Color(0xFFF5A623)
                          : Colors.grey.shade400,
                    ),
                    onExpansionChanged: (v) =>
                        setState(() => _expanded = v ? i : null),
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                            sw * 0.04, 0, sw * 0.04, sw * 0.04),
                        child: Text(faq['a']!,
                            style: TextStyle(
                                fontSize: sw * 0.03,
                                color: Colors.grey.shade600,
                                height: 1.5)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}