import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets/logout_dialog.dart';
import 'edit_profile_screen.dart';
import 'my_orders_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'faq_screen.dart';
import 'notification_screen.dart';
import 'payment_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  const ProfileScreen({super.key, this.onNavigate});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await DbService.getCurrentUser();
    if (mounted) setState(() { _user = user; _loading = false; });
  }

  String get _username => _user?['username'] as String? ?? 'User';
  String get _phone    => _user?['phone']    as String? ?? '';
  String get _email    => _user?['email']    as String? ?? '${_username.toLowerCase()}@gmail.com';

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Color(0xFFF5A623))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Header bar
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                  horizontal: sw * 0.04, vertical: 14),
              child: Row(children: [
                Text('Profile',
                    style: TextStyle(
                        fontSize: sw * 0.045,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFF5A623))),
                const Spacer(),
                GestureDetector(
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                            username: _username,
                            phone: _phone,
                            email: _email,
                            onUpdated: _loadUser)));
                  },
                  child: Text('Edit',
                      style: TextStyle(
                          fontSize: sw * 0.035,
                          color: const Color(0xFFF5A623),
                          fontWeight: FontWeight.w600)),
                ),
              ]),
            ),

            // ── Personal Details card
            Container(
              margin: EdgeInsets.all(sw * 0.04),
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
                Text('Personal Details',
                    style: TextStyle(
                        fontSize: sw * 0.035,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                SizedBox(height: sw * 0.04),
                Row(children: [
                  // Avatar
                  Container(
                    width: sw * 0.16, height: sw * 0.16,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623).withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFFF5A623).withOpacity(0.4),
                          width: 2),
                    ),
                    child: Icon(Icons.person,
                        size: sw * 0.09,
                        color: const Color(0xFFF5A623)),
                  ),
                  SizedBox(width: sw * 0.04),
                  // Info
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(_username,
                          style: TextStyle(
                              fontSize: sw * 0.038,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: sw * 0.01),
                      Text(_email,
                          style: TextStyle(
                              fontSize: sw * 0.03,
                              color: Colors.grey.shade600)),
                      SizedBox(height: sw * 0.005),
                      Text(_phone,
                          style: TextStyle(
                              fontSize: sw * 0.03,
                              color: Colors.grey.shade600)),
                    ]),
                  ),
                ]),
                SizedBox(height: sw * 0.04),
                // Quick action icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _QuickAction(
                      icon: Icons.shopping_bag_outlined,
                      label: 'My Orders',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const MyOrdersScreen())),
                    ),
                    _QuickAction(
                      icon: Icons.bookmark_border,
                      label: 'Favorites',
                      onTap: () => widget.onNavigate?.call(2),
                    ),
                    _QuickAction(
                      icon: Icons.star_border,
                      label: 'Rate Us',
                      onTap: () => _showRateDialog(context, sw),
                    ),
                    _QuickAction(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => SettingsScreen(
                                  username: _username,
                                  phone: _phone,
                                  email: _email,
                                  onUpdated: _loadUser,
                                  onNavigate: widget.onNavigate))),
                    ),
                  ],
                ),
              ]),
            ),

            // ── Menu items
            Container(
              margin: EdgeInsets.symmetric(horizontal: sw * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8)],
              ),
              child: Column(children: [
                _MenuItem(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Your Orders',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const MyOrdersScreen())),
                ),
                _Divider(),
                _MenuItem(
                  icon: Icons.feedback_outlined,
                  label: 'Feedback & Returns',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => HelpScreen())),
                ),
                _Divider(),
                _MenuItem(
                  icon: Icons.help_outline,
                  label: 'Help',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => HelpScreen())),
                ),
                _Divider(),
                  _MenuItem(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationScreen(),
                      ),
                    ),
                  ),

                  _Divider(),

                  _MenuItem(
                    icon: Icons.payment_outlined,
                    label: 'Payment History',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PaymentHistoryScreen(),
                      ),
                    ),
                  ),

                  _Divider(),

                  _MenuItem(
                    icon: Icons.help_center_outlined,
                    label: 'FAQ',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FaqScreen(),
                      ),
                    ),
                  ),
              ]),
            ),

            SizedBox(height: sw * 0.04),

            // ── Rate + Logout
            Container(
              margin: EdgeInsets.symmetric(horizontal: sw * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8)],
              ),
              child: Column(children: [
                _MenuItem(
                  icon: Icons.star_outline,
                  label: 'Rate us',
                  onTap: () => _showRateDialog(context, sw),
                ),
                _Divider(),
                _MenuItem(
                  icon: Icons.logout,
                  label: 'Log Out',
                  iconColor: Colors.red.shade400,
                  textColor: Colors.red.shade400,
                  onTap: () => showLogoutDialog(context),
                ),
              ]),
            ),
            SizedBox(height: sw * 0.06),
          ]),
        ),
      ),
    );
  }

  void _showRateDialog(BuildContext context, double sw) {
    int _rating = 0;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: EdgeInsets.all(sw * 0.06),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Rate FluffUp',
                  style: TextStyle(
                      fontSize: sw * 0.045,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: sw * 0.02),
              Text('How was your experience?',
                  style: TextStyle(
                      fontSize: sw * 0.032, color: Colors.grey)),
              SizedBox(height: sw * 0.04),
              Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) => GestureDetector(
                    onTap: () => setS(() => _rating = i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        i < _rating ? Icons.star : Icons.star_border,
                        color: const Color(0xFFF5A623),
                        size: sw * 0.09,
                      ),
                    ),
                  ))),
              SizedBox(height: sw * 0.04),
              GestureDetector(
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Thank you for your rating! 🐾'),
                      backgroundColor: Color(0xFFF5A623),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: sw * 0.035),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Text('Submit',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Container(
          width: sw * 0.12, height: sw * 0.12,
          decoration: BoxDecoration(
            color: const Color(0xFFF5A623).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFFF5A623), size: sw * 0.06),
        ),
        SizedBox(height: sw * 0.01),
        Text(label,
            style: TextStyle(fontSize: sw * 0.024, color: Colors.grey.shade600)),
      ]),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor, textColor;
  const _MenuItem({
    required this.icon, required this.label, required this.onTap,
    this.iconColor, this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: sw * 0.04, vertical: sw * 0.038),
        child: Row(children: [
          Icon(icon,
              color: iconColor ?? const Color(0xFFF5A623), size: sw * 0.055),
          SizedBox(width: sw * 0.03),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: sw * 0.034,
                    fontWeight: FontWeight.w500,
                    color: textColor ?? Colors.black87)),
          ),
          Icon(Icons.chevron_right,
              color: Colors.grey.shade400, size: sw * 0.05),
        ]),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, indent: 16, endIndent: 16,
        color: Colors.grey.shade100);
  }
}