import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import '../services/api_service.dart';
import '../models/chat_message.dart';
import '../models/user.dart';

class ChatScreen extends StatefulWidget {
  final User user;
  final int receiverId;
  final String receiverName;
  final String? receiverPhoto; // Tambahkan ini

  const ChatScreen({
    super.key, 
    required this.user, 
    required this.receiverId, 
    required this.receiverName,
    this.receiverPhoto, // Tambahkan ini
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ApiService api = ApiService();
  bool isAnonim = false;
  List<ChatMessage> messages = [];
  bool isLoading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _startPolling();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _messageController.dispose();
    super.dispose();
  }

  void _startPolling() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _loadMessages(silent: true);
    });
  }

  void _loadMessages({bool silent = false}) async {
    if (!silent) setState(() => isLoading = true);
    try {
      final msgs = await api.getChatMessages(widget.user.idUser, widget.receiverId);
      if (mounted) {
        setState(() {
          messages = msgs;
          isLoading = false;
        });
      }
    } catch (e) {
      if (!silent) setState(() => isLoading = false);
    }
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final newMessage = ChatMessage(
      senderId: widget.user.idUser,
      receiverId: widget.receiverId,
      message: text,
      timestamp: DateTime.now(),
      isAnonim: isAnonim,
      senderRole: 'siswa',
    );

    setState(() {
      messages.add(newMessage);
      _messageController.clear();
    });

    // Kirim ke server
    await api.sendMessage(newMessage);
    
    // Beri jeda sedikit agar server selesai memproses sebelum refresh
    Future.delayed(const Duration(milliseconds: 500), () => _loadMessages());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    
    // Logika pemilihan gambar berdasarkan nama di layar chat
    ImageProvider profileImage;
    if (widget.receiverName.contains('Siti Aminah')) {
      profileImage = const AssetImage('assets/images/gurubk1.jpeg');
    } else if (widget.receiverName.contains('Andi Wijaya')) {
      profileImage = const AssetImage('assets/images/gurubk2.jpeg');
    } else {
      profileImage = const NetworkImage('https://i.pravatar.cc/150?img=32');
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0F5FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A237E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE8F0F9),
              backgroundImage: profileImage,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.receiverName,
                    style: const TextStyle(color: Color(0xFF1A237E), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Online',
                    style: TextStyle(color: Colors.green, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              const Text('Anonim', style: TextStyle(color: Colors.grey, fontSize: 12)),
              Switch(
                value: isAnonim,
                onChanged: (val) => setState(() => isAnonim = val),
                activeThumbColor: const Color(0xFF3F51B5),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    reverse: true,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      // Tampilkan dari yang terbaru di paling bawah
                      final msg = messages.reversed.toList()[index];
                      final isMe = msg.senderId == widget.user.idUser;
                      return _buildMessageBubble(msg, isMe, isDark);
                    },
                  ),
          ),
          _buildMessageInput(isDark),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isMe, bool isDark) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe 
              ? const Color(0xFF3F51B5) 
              : (isDark ? Colors.white10 : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 20 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 20),
          ),
          boxShadow: [
            if (!isMe)
              BoxShadow(
                color: Colors.black.withOpacity(0.05), 
                blurRadius: 5, 
                offset: const Offset(0, 2)
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.message,
              style: TextStyle(
                color: isMe ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                color: isMe ? Colors.white70 : Colors.grey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _messageController,
                decoration: const InputDecoration(
                  hintText: 'Tulis pesan...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: _sendMessage,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF3F51B5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
