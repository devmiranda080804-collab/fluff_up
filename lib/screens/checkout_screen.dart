import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../services/cart_service.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../services/stripe_service.dart';
import '../services/db_service.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> items;
  final double subtotal, shipping, total;
  final Function(int)? onNavigate;

  const CheckoutScreen({
    super.key,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
    this.onNavigate,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _emailCtrl = TextEditingController(text: 'user@gmail.com');
  final _phoneCtrl = TextEditingController(text: '+63 912 345 6789');

  String _address = 'Tap to set delivery location';
  bool _locationSet = false;
  String _paymentMethod = 'Cash on Delivery';

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const MapPickerScreen()),
    );
    if (result != null && mounted) {
      setState(() {
        _address = result;
        _locationSet = true;
      });
    }
  }

  Future<void> _openPaymentMethodPicker() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentMethodScreen(selected: _paymentMethod),
      ),
    );
    if (result != null && mounted) {
      setState(() => _paymentMethod = result);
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
        title: Text('Checkout',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.045)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(sw * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Information
            _sectionLabel('Contact Information', sw),
            SizedBox(height: sw * 0.03),
            _inputField(ctrl: _emailCtrl, icon: Icons.email_outlined,
                hint: 'Email', sw: sw),
            SizedBox(height: sw * 0.025),
            _inputField(ctrl: _phoneCtrl, icon: Icons.phone_outlined,
                hint: 'Phone', sw: sw),
            SizedBox(height: sw * 0.045),

            // Address
            _sectionLabel('Address', sw),
            SizedBox(height: sw * 0.03),
            GestureDetector(
              onTap: _openMapPicker,
              child: Container(
                padding: EdgeInsets.all(sw * 0.04),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _locationSet
                        ? const Color(0xFFF5A623)
                        : Colors.grey.shade200,
                  ),
                  boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                ),
                child: Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.location_on,
                        color: Color(0xFFF5A623), size: 22),
                  ),
                  SizedBox(width: sw * 0.03),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Delivery Location',
                          style: TextStyle(
                              fontSize: sw * 0.027,
                              color: Colors.grey.shade500)),
                      SizedBox(height: sw * 0.005),
                      Text(_address, maxLines: 2,
                          style: TextStyle(
                              fontSize: sw * 0.032,
                              fontWeight: FontWeight.w500,
                              color: _locationSet
                                  ? Colors.black87
                                  : Colors.grey)),
                    ]),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ]),
              ),
            ),
            SizedBox(height: sw * 0.045),

            // Payment Method
            _sectionLabel('Payment Method', sw),
            SizedBox(height: sw * 0.03),
            GestureDetector(
              onTap: _openPaymentMethodPicker,
              child: Container(
                padding: EdgeInsets.all(sw * 0.04),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                ),
                child: Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.payment,
                        color: Color(0xFFF5A623), size: 22),
                  ),
                  SizedBox(width: sw * 0.03),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Payment Method',
                          style: TextStyle(
                              fontSize: sw * 0.027,
                              color: Colors.grey.shade500)),
                      SizedBox(height: sw * 0.005),
                      Text(_paymentMethod,
                          style: TextStyle(
                              fontSize: sw * 0.032,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87)),
                    ]),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ]),
              ),
            ),
            SizedBox(height: sw * 0.045),

            // Order Summary
            _sectionLabel('Order Summary', sw),
            SizedBox(height: sw * 0.03),
            Container(
              padding: EdgeInsets.all(sw * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.04), blurRadius: 6)],
              ),
              child: Column(children: [
                ...widget.items.map((item) => Padding(
                      padding: EdgeInsets.only(bottom: sw * 0.025),
                      child: Row(children: [
                        Container(
                          width: sw * 0.12, height: sw * 0.12,
                          decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8)),
                          child: Icon(item.product.icon,
                              size: sw * 0.07,
                              color: item.product.iconColor.withOpacity(0.6)),
                        ),
                        SizedBox(width: sw * 0.03),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(item.product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: sw * 0.03,
                                    fontWeight: FontWeight.w500)),
                            Text('x${item.quantity}',
                                style: TextStyle(
                                    fontSize: sw * 0.027, color: Colors.grey)),
                          ]),
                        ),
                        Text(
                          '₱${(item.product.price * item.quantity).toStringAsFixed(2)}',
                          style: TextStyle(
                              fontSize: sw * 0.032,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFF5A623)),
                        ),
                      ]),
                    )),
                const Divider(),
                _summaryRow('Subtotal',
                    '₱${widget.subtotal.toStringAsFixed(2)}', sw),
                SizedBox(height: sw * 0.015),
                _summaryRow('Shipping',
                    '₱${widget.shipping.toStringAsFixed(2)}', sw),
                SizedBox(height: sw * 0.015),
                _summaryRow('Total',
                    '₱${widget.total.toStringAsFixed(2)}', sw, bold: true),
              ]),
            ),
            SizedBox(height: sw * 0.06),

            // Payment Button (with full logic + notifications & payment history)
            GestureDetector(
              onTap: () async {
                // 1️⃣ Location check
                if (!_locationSet) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please set delivery location'),
                      backgroundColor: Colors.red,
                    ));
                  return;
                }

                // 2️⃣ Internet check
                final isOnline = await ConnectivityService.isOnline();
                if (!isOnline) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No internet connection. Cannot process payment.'),
                      backgroundColor: Colors.red,
                    ));
                  return;
                }

                // 3️⃣ Stripe payment if card
                String? stripePaymentId;
                if (_paymentMethod == 'Credit/Debit Card') {
                  final result = await StripeService.processPayment(
                    amount: widget.total,
                  );
                  if (!result['success']) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(result['message'] ?? 'Payment failed'),
                      backgroundColor: Colors.red,
                    ));
                    return;
                  }
                  stripePaymentId = result['payment_intent_id'];
                }

                // 4️⃣ Show loading
                if (!mounted) return;
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => const Center(
                    child: CircularProgressIndicator(color: Color(0xFFF5A623)),
                  ),
                );

                // 5️⃣ Save order to Laravel (returns bool)
                final bool success = await ApiService.saveOrder(
                  total: widget.total,
                  address: _address,
                  paymentMethod: _paymentMethod,
                  stripePaymentId: stripePaymentId,
                  items: widget.items.map((i) => {
                    'product_id': i.product.id,
                    'product_name': i.product.name,
                    'quantity': i.quantity,
                    'price': i.product.price,
                  }).toList(),
                );

                if (!success) {
                  if (!mounted) return;
                  Navigator.pop(context); // close loading
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to save order. Please try again.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                // ✅ Generate local order ID
                final String localOrderId = DateTime.now().millisecondsSinceEpoch.toString();
                final int? userId = await DbService.getCurrentUserId();

                // ✅ Save order to local storage (DbService using SharedPreferences)
                await DbService.saveOrder({
                  'id': localOrderId,
                  'user_id': userId ?? 0,
                  'total': widget.total,
                  'address': _address,
                  'payment_method': _paymentMethod,
                  'status': 'pending',
                  'stripe_payment_id': stripePaymentId ?? '',
                  'items': widget.items.map((i) => {
                    'product_name': i.product.name,
                    'quantity': i.quantity,
                    'price': i.product.price,
                  }).toList(),
                  'created_at': DateTime.now().toIso8601String(),
                });

                // ✅ ADD NOTIFICATIONS
                final now = DateTime.now();
                final timeStr = '${now.month}/${now.day} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';

                await DbService.saveNotification({
                  'id': '${localOrderId}_confirm',
                  'title': 'Order Confirmed',
                  'subtitle': 'Your order #$localOrderId has been confirmed.',
                  'time': timeStr,
                });

                await DbService.saveNotification({
                  'id': '${localOrderId}_payment',
                  'title': 'Payment Successful',
                  'subtitle': 'Payment of ₱${widget.total.toStringAsFixed(2)} via $_paymentMethod was successful.',
                  'time': timeStr,
                });

                // ✅ ADD PAYMENT HISTORY
                await DbService.savePaymentHistory({
                  'id': localOrderId,
                  'method': _paymentMethod,
                  'amount': '₱${widget.total.toStringAsFixed(2)}',
                  'date': timeStr,
                  'order_id': localOrderId,
                });

                // 6️⃣ Clear cart
                await CartService.clearCart();

                if (!mounted) return;
                Navigator.pop(context); // close loading

                // Small delay to avoid jank
                await Future.delayed(Duration.zero);

                // 7️⃣ Go to success screen
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentSuccessScreen(
                      total: widget.total,
                      method: _paymentMethod,
                      onNavigate: widget.onNavigate,
                    ),
                  ),
                  (route) => route.isFirst,
                );
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: sw * 0.042),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5A623),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(
                      color: const Color(0xFFF5A623).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4))],
                ),
                child: Center(
                  child: Text('Payment',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: sw * 0.042,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            SizedBox(height: sw * 0.04),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, double sw) => Text(text,
      style: TextStyle(
          fontSize: sw * 0.04,
          fontWeight: FontWeight.bold,
          color: Colors.black87));

  Widget _inputField({
    required TextEditingController ctrl,
    required IconData icon,
    required String hint,
    required double sw,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: const Color(0xFFF5A623).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: const Color(0xFFF5A623), size: 20),
        ),
        Expanded(
          child: TextField(
            controller: ctrl,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 14),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _summaryRow(String label, String value, double sw,
      {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: sw * 0.033,
                fontWeight:
                    bold ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                fontSize: bold ? sw * 0.038 : sw * 0.033,
                fontWeight: FontWeight.bold,
                color: bold
                    ? const Color(0xFFF5A623)
                    : Colors.black87)),
      ],
    );
  }
}

// ── PAYMENT METHOD SCREEN (unchanged) ─────────────────────────────────────────
class PaymentMethodScreen extends StatelessWidget {
  final String selected;
  const PaymentMethodScreen({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final methods = [
      {'label': 'Cash on Delivery', 'icon': Icons.delivery_dining},
      {'label': 'GCash', 'icon': Icons.account_balance_wallet},
      {'label': 'Maya', 'icon': Icons.account_balance_wallet_outlined},
      {'label': 'Credit/Debit Card', 'icon': Icons.credit_card},
    ];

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
        title: Text('Payment Method',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.042,
                color: Colors.black87)),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(sw * 0.04),
        itemCount: methods.length,
        itemBuilder: (_, i) {
          final method = methods[i];
          final isSelected = selected == method['label'];
          return GestureDetector(
            onTap: () => Navigator.pop(context, method['label']),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.all(sw * 0.04),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFF5A623).withOpacity(0.08)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFF5A623)
                      : Colors.grey.shade200,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.04), blurRadius: 6)],
              ),
              child: Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF5A623).withOpacity(0.15)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(method['icon'] as IconData,
                      color: isSelected
                          ? const Color(0xFFF5A623)
                          : Colors.grey.shade500,
                      size: 22),
                ),
                SizedBox(width: sw * 0.04),
                Expanded(
                  child: Text(method['label'] as String,
                      style: TextStyle(
                          fontSize: sw * 0.036,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFFF5A623)
                              : Colors.black87)),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle,
                      color: Color(0xFFF5A623), size: 22),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ── MAP PICKER SCREEN (unchanged) ─────────────────────────────────────────────
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapController _mapController = MapController();
  LatLng _pickedLocation = const LatLng(14.5995, 120.9842);
  String _address = 'Manila, Philippines';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _loading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _pickedLocation = LatLng(pos.latitude, pos.longitude);
        _address =
            '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
      });
      _mapController.move(_pickedLocation, 15);
    } catch (e) {
      debugPrint('Location error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return Scaffold(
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
        title: Text('Set Delivery Location',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.042,
                color: Colors.black87)),
      ),
      body: Column(children: [
        Expanded(
          child: Stack(children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _pickedLocation,
                initialZoom: 15,
                onTap: (tapPos, latlng) {
                  setState(() {
                    _pickedLocation = latlng;
                    _address =
                        '${latlng.latitude.toStringAsFixed(4)}, ${latlng.longitude.toStringAsFixed(4)}';
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.fluff_up',
                ),
                MarkerLayer(markers: [
                  Marker(
                    point: _pickedLocation,
                    width: 40, height: 40,
                    child: const Icon(Icons.location_on,
                        color: Color(0xFFF5A623), size: 40),
                  ),
                ]),
              ],
            ),
            if (_loading)
              const Center(child: CircularProgressIndicator(
                  color: Color(0xFFF5A623))),

            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: EdgeInsets.all(sw * 0.04),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, -2))],
                ),
                child: Row(children: [
                  const Icon(Icons.location_on,
                      color: Color(0xFFF5A623), size: 20),
                  SizedBox(width: sw * 0.02),
                  Expanded(
                    child: Text(_address,
                        style: TextStyle(
                            fontSize: sw * 0.032,
                            fontWeight: FontWeight.w500),
                        maxLines: 2),
                  ),
                ]),
              ),
            ),
          ]),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
              sw * 0.04, sw * 0.03, sw * 0.04, sw * 0.05),
          child: GestureDetector(
            onTap: () => Navigator.pop(context, _address),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: sw * 0.04),
              decoration: BoxDecoration(
                color: const Color(0xFFF5A623),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(
                    color: const Color(0xFFF5A623).withOpacity(0.35),
                    blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: const Center(
                child: Text('Confirm Location',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}