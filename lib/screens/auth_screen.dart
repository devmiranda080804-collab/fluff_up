import 'package:flutter/material.dart';
import 'otp_screen.dart';
import 'forgot_password_screen.dart';
import 'home_screen.dart';
import '../services/db_service.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 32),
              Image.asset(
                'assets/images/logo_icon.png',
                height: 80,
                errorBuilder: (_, __, ___) => const Icon(
                    Icons.pets, size: 70, color: Color(0xFFF5A623)),
              ),
              const SizedBox(height: 24),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                decoration: BoxDecoration(
                  border: Border(
                      bottom: BorderSide(
                          color: Colors.grey.shade200, width: 1)),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: const Color(0xFFF5A623),
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelColor: const Color(0xFFF5A623),
                  unselectedLabelColor: Colors.grey,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                  unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 16),
                  tabs: const [
                    Tab(text: 'Login'),
                    Tab(text: 'Signup'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 520,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _LoginTab(),
                    _SignupTab(
                      onSwitchToLogin: () =>
                          _tabController.animateTo(0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── LOGIN ─────────────────────────────────────────────────────────────────────
class _LoginTab extends StatefulWidget {
  @override
  State<_LoginTab> createState() => _LoginTabState();
}

class _LoginTabState extends State<_LoginTab> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _userCtrl.text.trim();
    final password = _passCtrl.text;

    if (username.isEmpty || password.isEmpty) {
      _showDialog('Please fill in all fields.', false);
      return;
    }

    // ── Check internet FIRST ───────────────────────────────────────────────
    bool isOnline = false;
    try {
      isOnline = await ConnectivityService.isOnline()
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      isOnline = false;
    }

    if (!isOnline) {
      _showDialog(
        'No internet connection.\nPlease connect to WiFi or mobile data to log in.',
        false,
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // ── Try Laravel API login first ──────────────────────────────────────
      final result = await ApiService.login(
        username: username,
        password: password,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () =>
            {'success': false, 'message': 'Login timed out. Please try again.'},
      );

      if (!mounted) return;
      setState(() => _loading = false);

      if (result['success'] == true) {
        // Save session locally using new DbService.saveSession()
        final token = result['token'] as String? ?? '';
        final user  = result['user']  as Map<String, dynamic>? ??
            {'username': username, 'phone': ''};

        await DbService.saveSession(token: token, user: user);

        _showDialog('Login successful', true, onOk: () {
          Navigator.of(context).pop();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (_) => false,
          );
        });
      } else {
        final msg = result['message'] as String? ??
            'Incorrect username or password.';
        _showDialog(msg, false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showDialog('Something went wrong. Please try again.', false);
    }
  }

  void _showDialog(String msg, bool success, {VoidCallback? onOk}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _StatusDialog(message: msg, isSuccess: success, onOk: onOk),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _InputField(
              controller: _userCtrl,
              hint: 'Username',
              icon: Icons.person_outline),
          const SizedBox(height: 14),
          _InputField(
            controller: _passCtrl,
            hint: 'Password',
            icon: Icons.lock_outline,
            obscure: _obscure,
            suffixIcon: IconButton(
              icon: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                  size: 20),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ForgotPasswordScreen())),
              child: const Text('Forgot password?',
                  style: TextStyle(
                      color: Color(0xFFF5A623),
                      fontWeight: FontWeight.w500)),
            ),
          ),
          const SizedBox(height: 4),
          _OrangeButton(
              label: 'Login',
              loading: _loading,
              onPressed: _login),
          const SizedBox(height: 14),
          const Text('or', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 14),
          _SocialButton(
              label: 'Log In with Facebook',
              color: const Color(0xFF1877F2),
              icon: Icons.facebook,
              onPressed: () {}),
          const SizedBox(height: 10),
          _SocialButton(
            label: 'Login with Google',
            color: Colors.white,
            textColor: Colors.black87,
            borderColor: Colors.grey.shade300,
            customIcon: const Text('G',
                style: TextStyle(
                    color: Color(0xFFEA4335),
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

// ── SIGNUP ────────────────────────────────────────────────────────────────────
class _SignupTab extends StatefulWidget {
  final VoidCallback onSwitchToLogin;
  const _SignupTab({required this.onSwitchToLogin});

  @override
  State<_SignupTab> createState() => _SignupTabState();
}

class _SignupTabState extends State<_SignupTab> {
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading  = false;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    final username = _usernameCtrl.text.trim();
    final phone    = _phoneCtrl.text.trim();
    final pass     = _passCtrl.text;
    final confirm  = _confirmCtrl.text;

    // ── Validations ───────────────────────────────────────────────────────
    if (username.isEmpty || phone.isEmpty ||
        pass.isEmpty || confirm.isEmpty) {
      _showDialog('Please fill in all fields.');
      return;
    }
    if (username.length < 3) {
      _showDialog('Username must be at least 3 characters.');
      return;
    }
    if (phone.length < 10) {
      _showDialog('Please enter a valid phone number.');
      return;
    }
    if (pass != confirm) {
      _showDialog('Passwords do not match.');
      return;
    }
    if (pass.length < 6) {
      _showDialog('Password must be at least 6 characters.');
      return;
    }

    // ── Check internet ────────────────────────────────────────────────────
    bool isOnline = false;
    try {
      isOnline = await ConnectivityService.isOnline()
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      isOnline = false;
    }

    if (!isOnline) {
      _showDialog(
          'No internet connection.\nPlease connect to sign up.');
      return;
    }

    setState(() => _loading = true);

    try {
      // ── Register via Laravel API ─────────────────────────────────────────
      final result = await ApiService.register(
        username: username,
        phone: phone,
        password: pass,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => {
          'success': false,
          'message': 'Registration timed out. Please try again.',
        },
      );

      if (!mounted) return;

      if (result['success'] != true) {
        setState(() => _loading = false);
        final msg = result['message'] as String? ?? 'Registration failed.';
        _showDialog(msg);
        return;
      }

      // ── Save user locally for offline use ────────────────────────────────
      await DbService.saveUserLocally(
        username: username,
        phone: phone,
        password: pass,
      );

      // ── Auto-login: save session with token from register response ────────
      final token = result['token'] as String? ?? '';
      final user  = result['user']  as Map<String, dynamic>? ??
          {'username': username, 'phone': phone};

      if (token.isNotEmpty) {
        await DbService.saveSession(token: token, user: user);
      } else {
        // Token not returned — do a login call
        try {
          final loginResult = await ApiService.login(
            username: username,
            password: pass,
          ).timeout(const Duration(seconds: 10));

          if (loginResult['success'] == true &&
              loginResult['token'] != null) {
            await DbService.saveSession(
              token: loginResult['token'] as String,
              user: loginResult['user'] as Map<String, dynamic>? ??
                  {'username': username, 'phone': phone},
            );
          }
        } catch (_) {
          // Ignore login failure — user can login later
        }
      }

      if (!mounted) return;
      setState(() => _loading = false);

      // ── Go to OTP ─────────────────────────────────────────────────────────
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            phoneNumber: phone,
            username: username,
            onVerified: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (_) => false,
              );
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showDialog('Something went wrong. Please try again.');
    }
  }

  void _showDialog(String msg) {
    showDialog(
      context: context,
      builder: (_) => _StatusDialog(message: msg, isSuccess: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            children: [
              const Text('Register',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF5A623))),
              const Spacer(),
              _MiniSocialBtn(
                  color: Colors.white,
                  border: Colors.grey.shade300,
                  child: const Text('G',
                      style: TextStyle(
                          color: Color(0xFFEA4335),
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  onPressed: () {}),
              const SizedBox(width: 8),
              _MiniSocialBtn(
                  color: const Color(0xFF1877F2),
                  child: const Icon(Icons.facebook,
                      color: Colors.white, size: 20),
                  onPressed: () {}),
            ],
          ),
          const SizedBox(height: 16),
          _InputField(controller: _usernameCtrl, hint: 'Username'),
          const SizedBox(height: 12),
          _InputField(
              controller: _phoneCtrl,
              hint: 'Phone Number',
              keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          _InputField(
            controller: _passCtrl,
            hint: 'Password',
            obscure: _obscure1,
            suffixIcon: IconButton(
              icon: Icon(
                  _obscure1 ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                  size: 20),
              onPressed: () =>
                  setState(() => _obscure1 = !_obscure1),
            ),
          ),
          const SizedBox(height: 12),
          _InputField(
            controller: _confirmCtrl,
            hint: 'Confirm Password',
            obscure: _obscure2,
            suffixIcon: IconButton(
              icon: Icon(
                  _obscure2 ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                  size: 20),
              onPressed: () =>
                  setState(() => _obscure2 = !_obscure2),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Already a Member? ',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              GestureDetector(
                onTap: widget.onSwitchToLogin,
                child: const Text('Login',
                    style: TextStyle(
                        color: Color(0xFFF5A623),
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _OrangeButton(
              label: 'Signup',
              loading: _loading,
              onPressed: _signUp),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ── SHARED WIDGETS ────────────────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const _InputField({
    required this.controller,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
              TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: icon != null
              ? Icon(icon, color: Colors.grey, size: 20)
              : null,
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

class _OrangeButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  const _OrangeButton(
      {required this.label,
      required this.onPressed,
      this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF5A623),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25)),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color? textColor, borderColor;
  final IconData? icon;
  final Widget? customIcon;
  final VoidCallback onPressed;
  const _SocialButton({
    required this.label,
    required this.color,
    required this.onPressed,
    this.textColor,
    this.borderColor,
    this.icon,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25)),
          elevation: 0,
          side: borderColor != null
              ? BorderSide(color: borderColor!)
              : null,
        ),
        icon: customIcon ??
            Icon(icon, color: textColor ?? Colors.white, size: 22),
        label: Text(label,
            style: TextStyle(
                color: textColor ?? Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _MiniSocialBtn extends StatelessWidget {
  final Color color;
  final Color? border;
  final Widget child;
  final VoidCallback onPressed;
  const _MiniSocialBtn({
    required this.color,
    required this.child,
    required this.onPressed,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: border != null ? Border.all(color: border!) : null,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _StatusDialog extends StatelessWidget {
  final String message;
  final bool isSuccess;
  final VoidCallback? onOk;
  const _StatusDialog(
      {required this.message,
      required this.isSuccess,
      this.onOk});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: isSuccess
                        ? const Color(0xFFF5A623)
                        : Colors.red.shade400,
                    width: 3),
              ),
              child: Icon(
                isSuccess ? Icons.check : Icons.close,
                size: 36,
                color: isSuccess
                    ? const Color(0xFFF5A623)
                    : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 24),
            SizedBox(
              width: 120,
              height: 44,
              child: ElevatedButton(
                onPressed: onOk ?? () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5A623),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22)),
                  elevation: 0,
                ),
                child: const Text('Ok',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}