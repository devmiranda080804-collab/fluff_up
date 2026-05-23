import 'package:flutter/material.dart';
import 'order_tracking_screen.dart';
import '../services/db_service.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      final orders = await DbService.getOrders();
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading orders: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load orders: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'My Orders',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: sw * 0.045,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFF5A623)))
          : _orders.isEmpty
              ? Center(
                  child: Text(
                    'No orders yet',
                    style: TextStyle(fontSize: sw * 0.04, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(sw * 0.04),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    return GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderTrackingScreen(order: order),
                          ),
                        );
                        _loadOrders(); // refresh pag bumalik (e.g., after cancel)
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: sw * 0.04),
                        padding: EdgeInsets.all(sw * 0.04),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  order['id'],
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: sw * 0.035,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: sw * 0.03,
                                    vertical: sw * 0.01,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5A623).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    order['status'],
                                    style: TextStyle(
                                      color: const Color(0xFFF5A623),
                                      fontWeight: FontWeight.bold,
                                      fontSize: sw * 0.028,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: sw * 0.025),
                            Text(
                              'Payment: ${order['payment_method']}',
                              style: TextStyle(fontSize: sw * 0.03, color: Colors.grey.shade700),
                            ),
                            SizedBox(height: sw * 0.01),
                            Text(
                              'Address: ${order['address']}',
                              style: TextStyle(fontSize: sw * 0.03, color: Colors.grey.shade700),
                            ),
                            SizedBox(height: sw * 0.02),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: sw * 0.032),
                                ),
                                Text(
                                  '₱${double.parse(order['total'].toString()).toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: sw * 0.035,
                                    color: const Color(0xFFF5A623),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: sw * 0.03),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(vertical: sw * 0.025),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5A623),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  'Track Order',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: sw * 0.032,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}