import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  final String username, phone, email;
  final VoidCallback? onUpdated;
  final Function(int)? onNavigate;
  const SettingsScreen({
    super.key,
    required this.username,
    required this.phone,
    required this.email,
    this.onUpdated,
    this.onNavigate,
  });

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
        title: Text('Settings',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.045)),
      ),
      body: ListView(
  padding: EdgeInsets.all(sw * 0.04),
  children: [

    // ── ACCOUNT ─────────────────────────────
    _SettingsGroup(
      title: 'Account',
      items: [

        // EDIT PROFILE
        _SettingsTile(
          icon: Icons.person_outline,
          title: 'Edit Profile',
          subtitle: 'Change your name, description and profile photo',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditProfileScreen(
                username: username,
                phone: phone,
                email: email,
                onUpdated: onUpdated,
              ),
            ),
          ),
        ),

        // NOTIFICATION SETTINGS
        _SettingsTile(
          icon: Icons.notifications_outlined,
          title: 'Notification Settings',
          subtitle: 'Manage your notification preferences',
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              builder: (_) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Notification Settings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SwitchListTile(
                        value: true,
                        onChanged: (v) {},
                        activeColor: const Color(0xFFF5A623),
                        title: const Text('Push Notifications'),
                      ),

                      SwitchListTile(
                        value: true,
                        onChanged: (v) {},
                        activeColor: const Color(0xFFF5A623),
                        title: const Text('Order Updates'),
                      ),

                      SwitchListTile(
                        value: false,
                        onChanged: (v) {},
                        activeColor: const Color(0xFFF5A623),
                        title: const Text('Promotional Messages'),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                );
              },
            );
          },
        ),

        // ACCOUNT SETTINGS
        _SettingsTile(
          icon: Icons.manage_accounts_outlined,
          title: 'Account Settings',
          subtitle: 'Manage your account information',
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              builder: (_) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Account Settings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Change Email'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Change Email clicked'),
                              backgroundColor: Color(0xFFF5A623),
                            ),
                          );
                        },
                      ),

                      ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: const Text('Change Password'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Change Password clicked'),
                              backgroundColor: Color(0xFFF5A623),
                            ),
                          );
                        },
                      ),

                      ListTile(
                        leading: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        title: const Text(
                          'Delete Account',
                          style: TextStyle(color: Colors.red),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pop(context);

                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete Account'),
                              content: const Text(
                                'Are you sure you want to delete your account?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Delete Account clicked',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Delete',
                                    style:
                                        TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    ),
  ],
    ));
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coming soon!'),
        backgroundColor: Color(0xFFF5A623),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _SettingsGroup({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.only(left: sw * 0.01, bottom: sw * 0.02),
        child: Text(title,
            style: TextStyle(
                fontSize: sw * 0.033,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600)),
      ),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.05), blurRadius: 6)],
        ),
        child: Column(
          children: items.map((item) {
            final idx = items.indexOf(item);
            return Column(children: [
              item,
              if (idx < items.length - 1)
                Divider(height: 1, indent: 16, endIndent: 16,
                    color: Colors.grey.shade100),
            ]);
          }).toList(),
        ),
      ),
    ]);
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _SettingsTile({
    required this.icon, required this.title,
    required this.subtitle, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(sw * 0.04),
        child: Row(children: [
          Container(
            width: sw * 0.1, height: sw * 0.1,
            decoration: BoxDecoration(
              color: const Color(0xFFF5A623).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                color: const Color(0xFFF5A623), size: sw * 0.05),
          ),
          SizedBox(width: sw * 0.03),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(title,
                  style: TextStyle(
                      fontSize: sw * 0.033,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87)),
              SizedBox(height: sw * 0.008),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: sw * 0.028,
                      color: Colors.grey.shade500)),
            ]),
          ),
          Icon(Icons.chevron_right,
              color: Colors.grey.shade400, size: sw * 0.05),
        ]),
      ),
    );
  }
}