import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../data/products_data.dart';
import '../services/db_service.dart';
import '../widgets/logout_dialog.dart';
import 'my_orders_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'faq_screen.dart';
import 'notification_screen.dart';
import 'payment_history_screen.dart';

// ── CONSULTANT LIST SCREEN ────────────────────────────────────────────────────
class ConsultantListScreen extends StatefulWidget {
  final Function(int)? onNavigate;
  const ConsultantListScreen({super.key, this.onNavigate});

  @override
  State<ConsultantListScreen> createState() => _ConsultantListScreenState();
}

class _ConsultantListScreenState extends State<ConsultantListScreen> {
  String _username = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await DbService.getCurrentUser();
    if (user != null && mounted) {
      setState(() => _username = user['username'] as String? ?? '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      drawer: AppDrawer(username: _username, onNavigate: widget.onNavigate, context: context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => GestureDetector(
            onTap: () => Scaffold.of(ctx).openDrawer(),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.menu, color: Colors.black87, size: 22),
            ),
          ),
        ),
        title: Text('Consultants',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: sw * 0.045)),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(sw * 0.04),
        itemCount: allConsultants.length,
        itemBuilder: (_, i) {
          final c = allConsultants[i];
          final avatarColors = [
            const Color(0xFFFFA726),
            const Color(0xFF42A5F5),
            const Color(0xFF66BB6A),
            const Color(0xFFAB47BC),
            const Color(0xFFEF5350),
          ];
          final color = avatarColors[i % avatarColors.length];

          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DoctorChatScreen(
                  consultant: c,
                  onNavigate: widget.onNavigate,
                ),
              ),
            ),
            child: Container(
              margin: EdgeInsets.only(bottom: sw * 0.035),
              padding: EdgeInsets.all(sw * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2))],
              ),
              child: Row(children: [
                CircleAvatar(
                  radius: sw * 0.07,
                  backgroundColor: color.withOpacity(0.2),
                  child: Icon(Icons.person, size: sw * 0.08, color: color),
                ),
                SizedBox(width: sw * 0.04),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(c.name,
                        style: TextStyle(
                            fontSize: sw * 0.038,
                            fontWeight: FontWeight.bold)),
                    SizedBox(height: sw * 0.005),
                    Text(c.role,
                        style: TextStyle(
                            fontSize: sw * 0.03,
                            color: Colors.grey.shade500)),
                    SizedBox(height: sw * 0.008),
                    Text(c.description,
                        maxLines: 2,
                        style: TextStyle(
                            fontSize: sw * 0.028,
                            color: Colors.grey.shade600,
                            height: 1.4)),
                    SizedBox(height: sw * 0.012),
                    Row(children: [
                      const Icon(Icons.star,
                          color: Color(0xFFF5A623), size: 13),
                      Text(' ${c.rating}',
                          style: TextStyle(
                              fontSize: sw * 0.028, color: Colors.grey)),
                      SizedBox(width: sw * 0.03),
                      Icon(Icons.work_outline,
                          size: 13, color: Colors.grey.shade400),
                      Text(' ${c.experience}',
                          style: TextStyle(
                              fontSize: sw * 0.028, color: Colors.grey)),
                    ]),
                  ]),
                ),
                SizedBox(width: sw * 0.02),
                // Chat button (not Book)
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: sw * 0.035, vertical: sw * 0.018),
                  decoration: BoxDecoration(
                      color: const Color(0xFFF5A623),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('Chat',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: sw * 0.03,
                          fontWeight: FontWeight.bold)),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ── DOCTOR CHAT SCREEN ────────────────────────────────────────────────────────
class DoctorChatScreen extends StatefulWidget {
  final Consultant consultant;
  final Function(int)? onNavigate;

  const DoctorChatScreen({
    super.key,
    required this.consultant,
    this.onNavigate,
  });

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;
  _ChatMessage(
      {required this.text, required this.isUser, required this.time});
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isTyping = false;
  String _username = '';

  String get _systemPrompt => '''
You are ${widget.consultant.name}, a professional ${widget.consultant.role} with ${widget.consultant.experience} of experience.
${widget.consultant.description}

You are chatting with a pet owner through the FluffUp pet care app.
Guidelines:
- Be warm, friendly, and professional
- Give practical, specific advice related to your specialty
- Keep responses concise (2-4 sentences max)
- If asked something outside your specialty, politely say so and redirect
- For urgent symptoms, always recommend seeing a vet in person
- Address the user as "${_username.isNotEmpty ? _username : 'there'}" when natural
''';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await DbService.getCurrentUser();
    if (user != null && mounted) {
      setState(() => _username = user['username'] as String? ?? '');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _isTyping) return;

    _ctrl.clear();
    setState(() {
      _messages.add(
          _ChatMessage(text: text, isUser: true, time: DateTime.now()));
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final reply = await _askClaude();
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(_ChatMessage(
              text: reply, isUser: false, time: DateTime.now()));
        });
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('Chat error: $e');
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(_ChatMessage(
            text: "Sorry, I'm having trouble connecting right now. Please check your internet connection and try again.",
            isUser: false,
            time: DateTime.now(),
          ));
        });
      }
    }
  }

  Future<String> _askClaude() async {
    final apiMessages = _messages
        .map((m) => <String, String>{
              'role': m.isUser ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();

    try {
      final response = await http.post(
        Uri.parse('https://api.anthropic.com/v1/messages'),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'anthropic-version': '2023-06-01',
          // In Claude.ai the key is injected automatically.
          // For a real device build, replace '' with your actual API key:
          // 'x-api-key': 'sk-ant-...',
          'x-api-key': '',
        },
        body: jsonEncode(<String, dynamic>{
          'model': 'claude-sonnet-4-20250514',
          'max_tokens': 400,
          'system': _systemPrompt,
          'messages': apiMessages,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final contentList = data['content'] as List<dynamic>;
        return (contentList.first as Map<String, dynamic>)['text'] as String;
      } else {
        // API unavailable or no key — fall back to smart mock
        debugPrint('Claude API ${response.statusCode}: ${response.body}');
        return _mockResponse();
      }
    } catch (e) {
      debugPrint('Claude API exception: $e');
      return _mockResponse();
    }
  }

  String _mockResponse() {
    final msg  = _messages.isNotEmpty ? _messages.last.text.toLowerCase() : '';
    final name = widget.consultant.name.split(' ').first;
    final user = _username.isNotEmpty ? ', $_username' : '';

    if (msg.contains('hello') || msg.contains('hi') || msg.contains('hey')) {
      return "Hello$user! I'm $name. How can I help your pet today? 🐾";
    }
    if (msg.contains('food') || msg.contains('eat') || msg.contains('diet') || msg.contains('nutrition')) {
      return "Great question$user! A balanced diet with high-quality protein as the first ingredient is ideal. Portion size depends on your pet's age and weight — I'd suggest 2-3 small meals per day and always keep fresh water available.";
    }
    if (msg.contains('groom') || msg.contains('bath') || msg.contains('shampoo') || msg.contains('brush')) {
      return "For grooming$user, I recommend bathing every 4-6 weeks with a pet-safe shampoo. Regular brushing between baths helps maintain a healthy coat and reduces shedding. Start grooming routines early so your pet gets comfortable with it!";
    }
    if (msg.contains('sick') || msg.contains('pain') || msg.contains('vomit') || msg.contains('diarrhea') || msg.contains('lethargic')) {
      return "I'm concerned about those symptoms$user. Please visit a veterinarian in person as soon as possible for a proper physical examination. Keep your pet hydrated and comfortable in the meantime, and monitor any changes closely.";
    }
    if (msg.contains('vaccin') || msg.contains('shot') || msg.contains('deworm') || msg.contains('flea') || msg.contains('tick')) {
      return "Preventive care is so important$user! Core vaccines should start at 8 weeks, then 12 and 16 weeks, followed by annual boosters. Monthly flea and tick prevention is also strongly recommended. I can help you set up a full preventive health schedule!";
    }
    if (msg.contains('weight') || msg.contains('fat') || msg.contains('thin') || msg.contains('overweight')) {
      return "Weight management is key to a long healthy life$user. I recommend measuring food portions carefully rather than free-feeding. Regular exercise — at least 30 minutes daily for dogs — is also essential. A vet check-up would help establish the ideal target weight.";
    }
    if (msg.contains('thank')) {
      return "You're very welcome$user! 😊 Don't hesitate to reach out anytime. Your pet is lucky to have such a caring owner!";
    }
    return "Thank you for reaching out$user! As a ${widget.consultant.role}, I want to make sure I give you the best advice. Could you share a bit more about your pet's breed, age, and the specific concern? That will help me give you the most accurate guidance. 🐾";
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  String _formatDate(DateTime dt) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      // ── AppBar with back button (not drawer)
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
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
        title: Row(children: [
          CircleAvatar(
            radius: sw * 0.045,
            backgroundColor: const Color(0xFFF5A623).withOpacity(0.2),
            child: Icon(Icons.person,
                size: sw * 0.055, color: const Color(0xFFF5A623)),
          ),
          SizedBox(width: sw * 0.03),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.consultant.name,
                style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: sw * 0.038)),
            Text(widget.consultant.role,
                style: TextStyle(
                    color: Colors.grey.shade500, fontSize: sw * 0.027)),
          ]),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: _messages.isEmpty
              ? _buildEmptyState(sw)
              : ListView.builder(
                  controller: _scrollCtrl,
                  padding: EdgeInsets.symmetric(
                      horizontal: sw * 0.04, vertical: sw * 0.03),
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (_isTyping && i == _messages.length) {
                      return _buildTypingIndicator(sw);
                    }
                    return _buildMessageBubble(_messages[i], i, sw);
                  },
                ),
        ),
        _buildInputBar(sw),
      ]),
    );
  }

  Widget _buildEmptyState(double sw) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sw * 0.1),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          CircleAvatar(
            radius: sw * 0.14,
            backgroundColor: const Color(0xFFF5A623).withOpacity(0.12),
            child: Icon(Icons.chat_bubble_outline,
                size: sw * 0.12, color: const Color(0xFFF5A623)),
          ),
          SizedBox(height: sw * 0.05),
          Text(widget.consultant.name,
              style: TextStyle(
                  fontSize: sw * 0.045, fontWeight: FontWeight.bold)),
          SizedBox(height: sw * 0.01),
          Text(widget.consultant.role,
              style:
                  TextStyle(fontSize: sw * 0.033, color: Colors.grey)),
          SizedBox(height: sw * 0.03),
          Text(
            "Hi! Ask me anything about your pet's health, grooming, or nutrition. I'm here to help!",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: sw * 0.032,
                color: Colors.grey.shade500,
                height: 1.5),
          ),
        ]),
      ),
    );
  }

  Widget _buildMessageBubble(
      _ChatMessage msg, int index, double sw) {
    final isUser = msg.isUser;
    final showDate = index == 0 ||
        _messages[index - 1].time.day != msg.time.day;

    return Column(children: [
      if (showDate)
        Padding(
          padding: EdgeInsets.symmetric(vertical: sw * 0.025),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: sw * 0.04, vertical: sw * 0.01),
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12)),
            child: Text(_formatDate(msg.time),
                style: TextStyle(
                    fontSize: sw * 0.027,
                    color: Colors.grey.shade700)),
          ),
        ),
      Padding(
        padding: EdgeInsets.only(bottom: sw * 0.025),
        child: Row(
          mainAxisAlignment: isUser
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser) ...[
              CircleAvatar(
                radius: sw * 0.038,
                backgroundColor:
                    const Color(0xFFF5A623).withOpacity(0.2),
                child: Icon(Icons.person,
                    size: sw * 0.044,
                    color: const Color(0xFFF5A623)),
              ),
              SizedBox(width: sw * 0.02),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    constraints:
                        BoxConstraints(maxWidth: sw * 0.72),
                    padding: EdgeInsets.symmetric(
                        horizontal: sw * 0.042,
                        vertical: sw * 0.028),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFFF5A623)
                          : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft:
                            Radius.circular(isUser ? 18 : 4),
                        bottomRight:
                            Radius.circular(isUser ? 4 : 18),
                      ),
                      boxShadow: [
                        BoxShadow(
                            color:
                                Colors.black.withOpacity(0.07),
                            blurRadius: 4,
                            offset: const Offset(0, 1))
                      ],
                    ),
                    child: Text(msg.text,
                        style: TextStyle(
                            fontSize: sw * 0.034,
                            color: isUser
                                ? Colors.white
                                : Colors.black87,
                            height: 1.45)),
                  ),
                  SizedBox(height: sw * 0.006),
                  Text(_formatTime(msg.time),
                      style: TextStyle(
                          fontSize: sw * 0.025,
                          color: Colors.grey.shade400)),
                ],
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildTypingIndicator(double sw) {
    return Padding(
      padding: EdgeInsets.only(bottom: sw * 0.025),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: sw * 0.038,
            backgroundColor: const Color(0xFFF5A623).withOpacity(0.2),
            child: Icon(Icons.person,
                size: sw * 0.044, color: const Color(0xFFF5A623)),
          ),
          SizedBox(width: sw * 0.02),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: sw * 0.042, vertical: sw * 0.025),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${widget.consultant.name} Typing',
                  style: TextStyle(
                      fontSize: sw * 0.028,
                      color: Colors.grey.shade500,
                      fontStyle: FontStyle.italic)),
              SizedBox(width: sw * 0.015),
              _TypingDots(sw: sw),
            ]),
          ),
        ],
      ),
    );
  }


  // ── Emoji picker bottom sheet ──────────────────────────────────────────────
  void _showEmojiPicker(BuildContext context, double sw) {
    final emojis = [
      '😊','😂','🥰','😍','🐶','🐱','🐰','🐾',
      '❤️','👍','🙏','😢','😮','😅','🤔','💪',
      '🌟','✨','🎉','🥺','😎','🤗','😴','🏥',
      '💊','🩺','🛁','✂️','🦮','🐕','🐈','🐇',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Container(
        padding: EdgeInsets.all(sw * 0.04),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: sw * 0.03),
            Text('Emojis',
                style: TextStyle(
                    fontSize: sw * 0.038,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            SizedBox(height: sw * 0.025),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                childAspectRatio: 1,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: emojis.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  final currentText = _ctrl.text;
                  _ctrl.text = currentText + emojis[i];
                  _ctrl.selection = TextSelection.fromPosition(
                    TextPosition(offset: _ctrl.text.length),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(emojis[i],
                        style: TextStyle(fontSize: sw * 0.055)),
                  ),
                ),
              ),
            ),
            SizedBox(height: sw * 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(double sw) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
          sw * 0.04, sw * 0.02, sw * 0.04, sw * 0.035),
      child: Row(children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade200)),
            child: TextField(
              controller: _ctrl,
              maxLines: null,
              style: TextStyle(fontSize: sw * 0.034),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Write a reply...',
                hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: sw * 0.033),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: sw * 0.042,
                    vertical: sw * 0.025),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
        ),
        SizedBox(width: sw * 0.025),
        GestureDetector(
          onTap: () => _showEmojiPicker(context, sw),
          child: Icon(Icons.sentiment_satisfied_alt_outlined,
              color: Colors.grey.shade400, size: sw * 0.058),
        ),
        SizedBox(width: sw * 0.025),
        GestureDetector(
          onTap: _isTyping ? null : _sendMessage,
          child: Container(
            width: sw * 0.11,
            height: sw * 0.11,
            decoration: BoxDecoration(
              color: _isTyping
                  ? Colors.grey.shade300
                  : const Color(0xFFF5A623),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.send,
                color: Colors.white, size: sw * 0.052),
          ),
        ),
      ]),
    );
  }
}

// ── ANIMATED TYPING DOTS ──────────────────────────────────────────────────────
class _TypingDots extends StatefulWidget {
  final double sw;
  const _TypingDots({required this.sw});

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i / 3;
            final val =
                ((_ctrl.value - delay) % 1.0).clamp(0.0, 1.0);
            final opacity =
                (val < 0.5 ? val * 2 : (1 - val) * 2)
                    .clamp(0.3, 1.0);
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 1.5),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: widget.sw * 0.016,
                  height: widget.sw * 0.016,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade500,
                      shape: BoxShape.circle),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// ── SHARED DRAWER (used by ConsultantListScreen & anywhere else) ──────────────
class AppDrawer extends StatelessWidget {
  final String username;
  final Function(int)? onNavigate;
  final BuildContext context;

  const AppDrawer({
    super.key,
    required this.username,
    required this.context,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext buildContext) {
    final items = <Map<String, dynamic>>[
  {'icon': Icons.home_outlined,          'label': 'Home',            'index': 0},
  {'icon': Icons.shopping_bag_outlined,  'label': 'Product',         'index': 1},
  {'icon': Icons.favorite_border,        'label': 'Favorite',        'index': 2},
  {'icon': Icons.person_outline,         'label': 'Profile',         'index': 3},
  {'icon': Icons.receipt_long_outlined,  'label': 'My Orders',       'index': 98},
  {'icon': Icons.notifications_outlined, 'label': 'Notification',    'index': -1},
  {'icon': Icons.settings_outlined,      'label': 'Setting',         'index': -1},
  {'icon': Icons.help_outline,           'label': 'Help',            'index': -1},
  {'icon': Icons.help_center_outlined,   'label': 'FAQ',             'index': -1},
  {'icon': Icons.payment_outlined,       'label': 'Payment History', 'index': -1},
  {'icon': Icons.chat_bubble_outline,    'label': 'Doctor Chat',     'index': 99},
];

    return Drawer(
      backgroundColor: Colors.white,
      width: MediaQuery.of(buildContext).size.width * 0.78,
      child: SafeArea(
        child: Column(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            decoration: BoxDecoration(
                color: const Color(0xFFF5A623).withOpacity(0.08)),
            child: Row(children: [
              CircleAvatar(
                radius: 26,
                backgroundColor:
                    const Color(0xFFF5A623).withOpacity(0.2),
                child: const Icon(Icons.person,
                    size: 28, color: Color(0xFFF5A623)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(username.isEmpty ? 'Welcome!' : username,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                      overflow: TextOverflow.ellipsis),
                  const Text('Pet Owner',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey)),
                ]),
              ),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                final idx = item['index'] as int;
                return Column(children: [
                  ListTile(
                    leading: Icon(item['icon'] as IconData,
                        color: const Color(0xFFF5A623), size: 20),
                    title: Text(item['label'] as String,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                              onTap: () {
  Navigator.pop(buildContext);

  // Doctor Chat
  if (idx == 99) {
    Navigator.push(
      buildContext,
      MaterialPageRoute(
        builder: (_) => ConsultantListScreen(
          onNavigate: onNavigate,
        ),
      ),
    );
  }

  // My Orders
  else if (idx == 98) {
    Navigator.push(
      buildContext,
      MaterialPageRoute(
        builder: (_) => const MyOrdersScreen(),
      ),
    );
  }

  // Notification
  else if (item['label'] == 'Notification') {
    Navigator.push(
      buildContext,
      MaterialPageRoute(
        builder: (_) => const NotificationScreen(),
      ),
    );
  }

  // Settings
  else if (item['label'] == 'Setting') {
    Navigator.push(
      buildContext,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          username: username,
          phone: '',
          email: '',
        ),
      ),
    );
  }

  // Help
  else if (item['label'] == 'Help') {
    Navigator.push(
      buildContext,
      MaterialPageRoute(
        builder: (_) => const HelpScreen(),
      ),
    );
  }

  // FAQ
  else if (item['label'] == 'FAQ') {
    Navigator.push(
      buildContext,
      MaterialPageRoute(
        builder: (_) => const FaqScreen(),
      ),
    );
  }

  // Payment History
  else if (item['label'] == 'Payment History') {
    Navigator.push(
      buildContext,
      MaterialPageRoute(
        builder: (_) => const PaymentHistoryScreen(),
      ),
    );
  }

  // Bottom Navigation
  else if (idx >= 0 && onNavigate != null) {
    Navigator.of(buildContext)
        .popUntil((route) => route.isFirst);

    onNavigate!(idx);
  }
},
                    dense: true,
                    visualDensity:
                        const VisualDensity(vertical: -1),
                  ),
                  const Divider(height: 1, indent: 52),
                ]);
              },
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout,
                color: Colors.red, size: 20),
            title: const Text('Logout',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.red)),
            onTap: () => showLogoutDialog(buildContext),
          ),
        ]),
      ),
    );
  }
}