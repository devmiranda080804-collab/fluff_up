import 'package:flutter/material.dart';
import '../services/db_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    final data = await DbService.getNotifications();
    setState(() {
      _notifications = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteNotification(int index) async {
    await DbService.deleteNotification(index);
    await _loadNotifications(); // refresh
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification deleted'), backgroundColor: Colors.red),
      );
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
            child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFFF5A623), size: 16),
          ),
        ),
        title: Text(
          'Notifications',
          style: TextStyle(color: const Color(0xFFF5A623), fontWeight: FontWeight.bold, fontSize: sw * 0.045),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFF5A623)))
          : _notifications.isEmpty
              ? Center(
                  child: Text('No notifications', style: TextStyle(fontSize: sw * 0.04, color: Colors.grey)),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(sw * 0.04),
                  itemCount: _notifications.length,
                  itemBuilder: (_, index) {
                    final n = _notifications[index];
                    return Dismissible(
                      key: Key(n['id'] ?? index.toString()),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _deleteNotification(index),
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Container(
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
                              child: const Icon(Icons.notifications_outlined, color: Color(0xFFF5A623)),
                            ),
                            SizedBox(width: sw * 0.03),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(n['title'], style: TextStyle(fontSize: sw * 0.034, fontWeight: FontWeight.bold)),
                                  SizedBox(height: sw * 0.01),
                                  Text(n['subtitle'], style: TextStyle(fontSize: sw * 0.03, color: Colors.grey.shade600)),
                                  if (n['time'] != null) ...[
                                    SizedBox(height: sw * 0.005),
                                    Text(n['time'], style: TextStyle(fontSize: sw * 0.025, color: Colors.grey.shade400)),
                                  ],
                                ],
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