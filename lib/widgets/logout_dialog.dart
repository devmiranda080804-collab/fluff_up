import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../screens/auth_screen.dart';

// Call this from any screen's logout button
Future<void> showLogoutDialog(BuildContext context) async {
  final sw = MediaQuery.of(context).size.width;
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: EdgeInsets.all(sw * 0.06),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: sw * 0.15, height: sw * 0.15,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.logout,
                  color: Colors.red.shade400, size: sw * 0.08),
            ),
            SizedBox(height: sw * 0.04),
            Text('Log Out',
                style: TextStyle(
                    fontSize: sw * 0.048,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            SizedBox(height: sw * 0.02),
            Text(
              'Are you sure you want to log out?',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: sw * 0.033,
                  color: Colors.grey.shade600,
                  height: 1.4),
            ),
            SizedBox(height: sw * 0.05),
            Row(children: [
              // Cancel
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(ctx, false),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: sw * 0.035),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text('Cancel',
                          style: TextStyle(
                              fontSize: sw * 0.035,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700)),
                    ),
                  ),
                ),
              ),
              SizedBox(width: sw * 0.03),
              // Confirm
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(ctx, true),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: sw * 0.035),
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3))],
                    ),
                    child: Center(
                      child: Text('Log Out',
                          style: TextStyle(
                              fontSize: sw * 0.035,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    ),
                  ),
                ),
              ),
            ]),
          ],
        ),
      ),
    ),
  );

  if (confirmed == true && context.mounted) {
    await DbService.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }
}