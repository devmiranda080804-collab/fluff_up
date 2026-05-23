import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/database_helper.dart';

class EditProfileScreen extends StatefulWidget {
  final String username, phone, email;
  final VoidCallback? onUpdated;
  const EditProfileScreen({
    super.key,
    required this.username,
    required this.phone,
    required this.email,
    this.onUpdated,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _nameCtrl  = TextEditingController(text: widget.username);
    _phoneCtrl = TextEditingController(text: widget.phone);
    _emailCtrl = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    if (_nameCtrl.text.trim().isEmpty) {
      _showMsg('Name cannot be empty'); return;
    }
    if (_passCtrl.text.isNotEmpty && _passCtrl.text != _confirmCtrl.text) {
      _showMsg('Passwords do not match'); return;
    }
    if (_passCtrl.text.isNotEmpty && _passCtrl.text.length < 6) {
      _showMsg('Password must be at least 6 characters'); return;
    }

    setState(() => _loading = true);

    try {
      // Update username in sessions table
      final uid = await DbService.getCurrentUserId();
      if (uid != null) {
        final db = DatabaseHelper.instance;

        // Update users table
        final updates = <String, dynamic>{
          'username': _nameCtrl.text.trim(),
          'phone'   : _phoneCtrl.text.trim(),
        };

        await db.update(DatabaseHelper.tUsers, updates,
            where: 'id = ?', whereArgs: [uid]);

        // Update session username
        await db.update(DatabaseHelper.tSessions,
            {'username': _nameCtrl.text.trim(), 'phone': _phoneCtrl.text.trim()},
            where: 'id = ?', whereArgs: [1]);
      }

      setState(() => _loading = false);
      widget.onUpdated?.call();

      if (!mounted) return;
      _showSuccessDialog();
    } catch (e) {
      setState(() => _loading = false);
      _showMsg('Update failed: ${e.toString()}');
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color(0xFFF5A623), width: 3)),
              child: const Icon(Icons.check,
                  size: 36, color: Color(0xFFF5A623)),
            ),
            const SizedBox(height: 16),
            const Text('Profile Updated Successfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(
              width: 120, height: 44,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context); // back to profile
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5A623),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22)),
                  elevation: 0,
                ),
                child: const Text('OK',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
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
        title: Text('Edit Profile',
            style: TextStyle(
                color: const Color(0xFFF5A623),
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.042)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(sw * 0.05),
        child: Column(children: [
          // Avatar
          Center(
            child: Stack(children: [
              Container(
                width: sw * 0.22, height: sw * 0.22,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5A623).withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: const Color(0xFFF5A623).withOpacity(0.4),
                      width: 2),
                ),
                child: Icon(Icons.person,
                    size: sw * 0.12, color: const Color(0xFFF5A623)),
              ),
              Positioned(
                bottom: 0, right: 0,
                child: Container(
                  width: 30, height: 30,
                  decoration: const BoxDecoration(
                      color: Color(0xFFF5A623), shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt,
                      color: Colors.white, size: 16),
                ),
              ),
            ]),
          ),
          SizedBox(height: sw * 0.06),

          _Field(ctrl: _nameCtrl,  label: 'Name',     hint: 'Enter your name', sw: sw),
          SizedBox(height: sw * 0.04),
          _Field(ctrl: _phoneCtrl, label: 'Phone',    hint: 'Enter your phone', sw: sw,
              keyboardType: TextInputType.phone),
          SizedBox(height: sw * 0.04),
          _Field(ctrl: _emailCtrl, label: 'Email',    hint: 'Enter your email address', sw: sw,
              keyboardType: TextInputType.emailAddress),
          SizedBox(height: sw * 0.04),
          _Field(ctrl: _passCtrl,  label: 'New Password',
              hint: 'Enter your new password', sw: sw,
              obscure: _obscurePass,
              suffixIcon: IconButton(
                icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility,
                    size: 18, color: Colors.grey),
                onPressed: () => setState(() => _obscurePass = !_obscurePass),
              )),
          SizedBox(height: sw * 0.04),
          _Field(ctrl: _confirmCtrl, label: 'Confirm Password',
              hint: 'Confirm your new password', sw: sw,
              obscure: _obscureConfirm,
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility,
                    size: 18, color: Colors.grey),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              )),
          SizedBox(height: sw * 0.06),

          // Update button
          GestureDetector(
            onTap: _loading ? null : _update,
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
              child: Center(
                child: _loading
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Update',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint;
  final double sw;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  const _Field({
    required this.ctrl, required this.label,
    required this.hint, required this.sw,
    this.obscure = false, this.suffixIcon, this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: TextStyle(
              fontSize: sw * 0.032,
              fontWeight: FontWeight.w600,
              color: Colors.black87)),
      SizedBox(height: sw * 0.015),
      Container(
        decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12)),
        child: TextField(
          controller: ctrl,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: TextStyle(fontSize: sw * 0.034),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
                color: Colors.grey.shade400, fontSize: sw * 0.033),
            border: InputBorder.none,
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
          ),
        ),
      ),
    ]);
  }
}