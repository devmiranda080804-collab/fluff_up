import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'home_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String username;
  final VoidCallback? onVerified;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.username,
    this.onVerified,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  late String _generatedOtp;
  bool _loading = false;

  int _secondsLeft = 60;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _generateAndSendOtp();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  String _generateOtp() {
    final rand = Random();
    return List.generate(6, (_) => rand.nextInt(10).toString()).join();
  }

  void _generateAndSendOtp() {
    _generatedOtp = _generateOtp();
    _otpController.clear();
    _startTimer();

    // Auto-fill OTP after 1.5 seconds to simulate receiving SMS
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _otpController.text = _generatedOtp; // ← FIXED: was .setText()
      }
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('OTP sent to ${widget.phoneNumber}'),
            backgroundColor: const Color(0xFFF5A623),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = 60;
      _canResend = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  void _resendOtp() {
    if (!_canResend) return;
    _generateAndSendOtp();
  }

  void _verifyOtp() {
    if (_otpController.text.length < 6) {
      _showDialog(message: 'Please enter the 6-digit OTP.', isSuccess: false);
      return;
    }

    setState(() => _loading = true);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() => _loading = false);

      if (_otpController.text == _generatedOtp) {
        _timer?.cancel();
        _showDialog(
          message: 'SignUp Successful',
          isSuccess: true,
          onOk: () {
            Navigator.of(context).pop();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (_) => false,
            );
          },
        );
      } else {
        _showDialog(
          message: 'Incorrect OTP. Please try again.',
          isSuccess: false,
        );
      }
    });
  }

  void _showDialog({
    required String message,
    required bool isSuccess,
    VoidCallback? onOk,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _StatusDialog(
        message: message,
        isSuccess: isSuccess,
        onOk: onOk,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 52,
      textStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Center(
                child: Image.asset(
                  'assets/images/logo_icon.png',
                  height: 70,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.pets,
                    size: 60,
                    color: Color(0xFFF5A623),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Enter  6  Digit  OTP',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF5A623),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the OTP code from the phone we just sent you.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 32),

              // OTP boxes
              Center(
                child: Pinput(
                  length: 6,
                  controller: _otpController,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: defaultPinTheme.copyDecorationWith(
                    border: Border.all(color: const Color(0xFFF5A623), width: 2),
                    color: Colors.white,
                  ),
                  onCompleted: (_) => _verifyOtp(),
                ),
              ),

              const SizedBox(height: 28),

              // Timer + Resend
              Row(
                children: [
                  Text(
                    "Didn't receive OTP Code?  ",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                  if (!_canResend)
                    Text(
                      '${_secondsLeft}s',
                      style: const TextStyle(
                        color: Color(0xFFF5A623),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: _resendOtp,
                      child: const Text(
                        'Resend',
                        style: TextStyle(
                          color: Color(0xFFF5A623),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFFF5A623),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 32),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5A623),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                    elevation: 0,
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Submit',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    '← Back',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── STATUS DIALOG ─────────────────────────────────────────────────────────────
class _StatusDialog extends StatelessWidget {
  final String message;
  final bool isSuccess;
  final VoidCallback? onOk;

  const _StatusDialog({
    required this.message,
    required this.isSuccess,
    this.onOk,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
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
                  width: 3,
                ),
              ),
              child: Icon(
                isSuccess ? Icons.check : Icons.close,
                size: 36,
                color: isSuccess ? const Color(0xFFF5A623) : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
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
                child: const Text(
                  'Ok',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}