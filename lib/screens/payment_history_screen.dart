import 'package:flutter/material.dart';
import '../services/db_service.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  List<Map<String, dynamic>> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    final data = await DbService.getPaymentHistory();
    setState(() {
      _payments = data;
      _isLoading = false;
    });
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
            child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFFF5A623), size: 16),
          ),
        ),
        title: Text(
          'Payment History',
          style: TextStyle(color: const Color(0xFFF5A623), fontWeight: FontWeight.bold, fontSize: sw * 0.045),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFF5A623)))
          : _payments.isEmpty
              ? Center(
                  child: Text('No payments yet', style: TextStyle(fontSize: sw * 0.04, color: Colors.grey)),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(sw * 0.04),
                  itemCount: _payments.length,
                  itemBuilder: (_, i) {
                    final p = _payments[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(sw * 0.04),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5A623).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.payment, color: Color(0xFFF5A623)),
                          ),
                          SizedBox(width: sw * 0.03),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p['method'], style: TextStyle(fontSize: sw * 0.034, fontWeight: FontWeight.bold)),
                                SizedBox(height: sw * 0.01),
                                Text(p['date'], style: TextStyle(fontSize: sw * 0.03, color: Colors.grey.shade600)),
                              ],
                            ),
                          ),
                          Text(p['amount'], style: TextStyle(fontSize: sw * 0.033, fontWeight: FontWeight.bold, color: const Color(0xFFF5A623))),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}