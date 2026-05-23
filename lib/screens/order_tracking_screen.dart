import 'package:flutter/material.dart';

class OrderTrackingScreen extends StatelessWidget {
  final Map<String, dynamic> order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final status = order['status'] as String? ?? 'pending';
    final items = order['items'] as List<dynamic>? ?? [];
    final total = double.tryParse(order['total'].toString()) ?? 0.0;

    // Tracking steps in order
    final steps = ['pending', 'confirmed', 'shipped', 'delivered'];
    final currentStep = steps.indexOf(status);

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
            child: const Icon(Icons.arrow_back_ios_new,
                color: Color(0xFFF5A623), size: 16),
          ),
        ),
        title: Text('Track Order #${order['id']}',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.042)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(sw * 0.04),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [

          // ── Tracking Timeline
          Container(
            padding: EdgeInsets.all(sw * 0.05),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8)],
            ),
            child: Column(children: [
              Text('Order Status',
                  style: TextStyle(
                      fontSize: sw * 0.04,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: sw * 0.05),
              _buildTimeline(sw, currentStep),
            ]),
          ),

          SizedBox(height: sw * 0.04),

          // ── Delivery Address
          _sectionCard(
            sw: sw,
            title: 'Delivery Address',
            child: Row(children: [
              const Icon(Icons.location_on,
                  color: Color(0xFFF5A623), size: 20),
              SizedBox(width: sw * 0.02),
              Expanded(
                child: Text(order['address'] ?? 'N/A',
                    style: TextStyle(
                        fontSize: sw * 0.032,
                        color: Colors.black87)),
              ),
            ]),
          ),

          SizedBox(height: sw * 0.03),

          // ── Payment Method
          _sectionCard(
            sw: sw,
            title: 'Payment Method',
            child: Row(children: [
              const Icon(Icons.payment,
                  color: Color(0xFFF5A623), size: 20),
              SizedBox(width: sw * 0.02),
              Text(order['payment_method'] ?? 'N/A',
                  style: TextStyle(
                      fontSize: sw * 0.032,
                      fontWeight: FontWeight.w500)),
            ]),
          ),

          SizedBox(height: sw * 0.03),

          // ── Order Items
          Container(
            padding: EdgeInsets.all(sw * 0.04),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8)],
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text('Order Items',
                  style: TextStyle(
                      fontSize: sw * 0.038,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: sw * 0.03),
              ...items.map((item) => Padding(
                    padding: EdgeInsets.only(bottom: sw * 0.025),
                    child: Row(children: [
                      Container(
                        width: sw * 0.12, height: sw * 0.12,
                        decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10)),
                        child: const Center(
                          child: Icon(Icons.pets,
                              color: Color(0xFFF5A623), size: 24),
                        ),
                      ),
                      SizedBox(width: sw * 0.03),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(item['product_name'] ?? '',
                              style: TextStyle(
                                  fontSize: sw * 0.032,
                                  fontWeight: FontWeight.w600)),
                          Text('Qty: ${item['quantity']}',
                              style: TextStyle(
                                  fontSize: sw * 0.028,
                                  color: Colors.grey)),
                        ]),
                      ),
                      Text(
                        '₱${double.tryParse(item['price'].toString())?.toStringAsFixed(2) ?? '0.00'}',
                        style: TextStyle(
                            fontSize: sw * 0.032,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFF5A623)),
                      ),
                    ]),
                  )),
              const Divider(),
              SizedBox(height: sw * 0.015),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Text('Total Amount',
                    style: TextStyle(
                        fontSize: sw * 0.035,
                        fontWeight: FontWeight.bold)),
                Text('₱${total.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: sw * 0.04,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFF5A623))),
              ]),
            ]),
          ),

          SizedBox(height: sw * 0.04),
        ]),
      ),
    );
  }

  Widget _buildTimeline(double sw, int currentStep) {
    final steps = [
      {'label': 'Order Placed', 'icon': Icons.receipt_outlined,
       'desc': 'Your order has been received'},
      {'label': 'Confirmed',    'icon': Icons.check_circle_outline,
       'desc': 'Order is being prepared'},
      {'label': 'Shipped',      'icon': Icons.local_shipping_outlined,
       'desc': 'Your order is on its way'},
      {'label': 'Delivered',    'icon': Icons.home_outlined,
       'desc': 'Order delivered successfully'},
    ];

    return Column(
      children: List.generate(steps.length, (i) {
        final isDone   = i <= currentStep;
        final isActive = i == currentStep;

        return Row(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Left side: icon + line
          Column(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: isDone
                    ? const Color(0xFFF5A623)
                    : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(steps[i]['icon'] as IconData,
                  color: isDone ? Colors.white : Colors.grey,
                  size: 18),
            ),
            if (i < steps.length - 1)
              Container(
                width: 2, height: 40,
                color: isDone
                    ? const Color(0xFFF5A623)
                    : Colors.grey.shade200,
              ),
          ]),
          const SizedBox(width: 16),
          // Right side: text
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(steps[i]['label'] as String,
                    style: TextStyle(
                        fontSize: sw * 0.034,
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isDone
                            ? Colors.black87
                            : Colors.grey.shade400)),
                Text(steps[i]['desc'] as String,
                    style: TextStyle(
                        fontSize: sw * 0.028,
                        color: isDone
                            ? Colors.grey.shade600
                            : Colors.grey.shade300)),
                SizedBox(height: i < steps.length - 1 ? 24 : 0),
              ]),
            ),
          ),
        ]);
      }),
    );
  }

  Widget _sectionCard({
    required double sw,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: EdgeInsets.all(sw * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        Text(title,
            style: TextStyle(
                fontSize: sw * 0.038,
                fontWeight: FontWeight.bold)),
        SizedBox(height: sw * 0.025),
        child,
      ]),
    );
  }
}