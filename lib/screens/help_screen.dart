import 'package:flutter/material.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _msgCtrl = TextEditingController();
  bool _sending = false;
  bool _sent    = false;

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMail() async {
    if (_msgCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please type your message first'),
          backgroundColor: Colors.red,
        ));
      return;
    }
    setState(() => _sending = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() { _sending = false; _sent = true; });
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
                borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.arrow_back_ios_new,
                color: Color(0xFFF5A623), size: 16),
          ),
        ),
        title: Text('Help',
            style: TextStyle(
                color: const Color(0xFFF5A623),
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.045)),
      ),
      body: Stack(children: [
        Padding(
          padding: EdgeInsets.all(sw * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Message box
              Container(
                height: sw * 0.4,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                ),
                child: TextField(
                  controller: _msgCtrl,
                  maxLines: null,
                  expands: true,
                  style: TextStyle(fontSize: sw * 0.033),
                  decoration: InputDecoration(
                    hintText: 'Type your message',
                    hintStyle: TextStyle(
                        color: Colors.grey.shade400, fontSize: sw * 0.033),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(sw * 0.04),
                  ),
                ),
              ),
              SizedBox(height: sw * 0.04),
              Text(
                'Lorem Ipsum has been the industry\'s standard dummy text '
                'ever since the 1500s, when an unknown printer took a gallery '
                'of type and scramble it to make a type specimen book.',
                style: TextStyle(
                    fontSize: sw * 0.031,
                    color: Colors.grey.shade600,
                    height: 1.5),
              ),
              const Spacer(),
              // Send Mail button
              GestureDetector(
                onTap: _sending ? null : _sendMail,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: sw * 0.042),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(
                        color: const Color(0xFFF5A623).withOpacity(0.35),
                        blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: Center(
                    child: _sending
                        ? const SizedBox(
                            width: 22, height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text('Send Mail',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: sw * 0.04,
                                fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              SizedBox(height: sw * 0.04),
            ],
          ),
        ),

        // Success overlay
        if (_sent)
          Center(
            child: Container(
              width: sw * 0.75,
              padding: EdgeInsets.all(sw * 0.07),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 16)],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFFF5A623), width: 2),
                  ),
                  child: const Icon(Icons.check,
                      color: Color(0xFFF5A623), size: 32),
                ),
                SizedBox(height: sw * 0.04),
                Text('Email Send Successful',
                    style: TextStyle(
                        fontSize: sw * 0.042,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                SizedBox(height: sw * 0.04),
                GestureDetector(
                  onTap: () {
                    setState(() { _sent = false; _msgCtrl.clear(); });
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: sw * 0.4,
                    padding: EdgeInsets.symmetric(vertical: sw * 0.03),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Center(
                      child: Text('OK',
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
      ]),
    );
  }
}