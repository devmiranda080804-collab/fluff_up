import 'package:flutter/material.dart';

// ── PAYMENT SUCCESS SCREEN ────────────────────────────────────────────────────
// PaymentScreen is no longer needed — checkout goes directly to success.
// This file only contains PaymentSuccessScreen.

class PaymentSuccessScreen extends StatefulWidget {
  final double total;
  final String method;
  final Function(int)? onNavigate;

  const PaymentSuccessScreen({
    super.key,
    required this.total,
    required this.method,
    this.onNavigate,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _circleCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _circleScale;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _circleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _circleScale =
        CurvedAnimation(parent: _circleCtrl, curve: Curves.elasticOut);
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _circleCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _fadeCtrl.forward();
    });
  }

  @override
  void dispose() {
    _circleCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  String get _orderId =>
      'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

  String get _txDate {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}, '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} '
        '${now.hour >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sw * 0.06),
          child: Column(children: [
            const Spacer(),

            // ── Animated success circle
            ScaleTransition(
              scale: _circleScale,
              child: Container(
                width: sw * 0.38, height: sw * 0.38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF5A623), Color(0xFFFFCA6C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [BoxShadow(
                      color: const Color(0xFFF5A623).withOpacity(0.35),
                      blurRadius: 20, spreadRadius: 4)],
                ),
                child: Icon(Icons.check_rounded,
                    color: Colors.white, size: sw * 0.2),
              ),
            ),

            SizedBox(height: sw * 0.06),

            FadeTransition(
              opacity: _fadeAnim,
              child: Column(children: [
                Text('Payment Successful!',
                    style: TextStyle(fontSize: sw * 0.055,
                        fontWeight: FontWeight.bold, color: Colors.black87)),
                SizedBox(height: sw * 0.02),
                Text(
                  'Your order has been placed successfully.\nWe\'ll deliver it right to your door! 🐾',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: sw * 0.032,
                      color: Colors.grey.shade500, height: 1.5),
                ),

                SizedBox(height: sw * 0.06),

                // ── Receipt card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(sw * 0.05),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(children: [
                    _ReceiptRow('Order ID', _orderId, sw, accent: true),
                    _Dotted(),
                    _ReceiptRow('Total Amount Paid',
                        '₱${widget.total.toStringAsFixed(2)}', sw, accent: true),
                    _Dotted(),
                    _ReceiptRow('Payment Method', widget.method, sw),
                    _Dotted(),
                    _ReceiptRow('Transaction Date', _txDate, sw),
                    _Dotted(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Status',
                            style: TextStyle(
                                fontSize: sw * 0.032,
                                color: Colors.grey.shade600)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.green.shade200)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                              width: 7, height: 7,
                              decoration: BoxDecoration(
                                  color: Colors.green.shade500,
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Text('Confirmed',
                                style: TextStyle(
                                    fontSize: sw * 0.028,
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      ],
                    ),
                  ]),
                ),

                SizedBox(height: sw * 0.06),

                // ── Back to Home (only button now)
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    widget.onNavigate?.call(0);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: sw * 0.042),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(
                          color: const Color(0xFFF5A623).withOpacity(0.4),
                          blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Center(
                      child: Text('Back to Home',
                          style: TextStyle(color: Colors.white,
                              fontSize: sw * 0.042,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ]),
            ),

            const Spacer(),
          ]),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label, value;
  final double sw;
  final bool accent;
  const _ReceiptRow(this.label, this.value, this.sw, {this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: sw * 0.03, color: Colors.grey.shade600)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontSize: sw * 0.03,
                    fontWeight: FontWeight.bold,
                    color: accent
                        ? const Color(0xFFF5A623)
                        : Colors.black87)),
          ),
        ],
      ),
    );
  }
}

class _Dotted extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
          30,
          (_) => Expanded(
                child: Container(
                    height: 1, color: Colors.grey.shade200),
              )),
    );
  }
}