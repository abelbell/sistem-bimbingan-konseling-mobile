class ChatMessage {
  final int? idChat;
  final int senderId;
  final int receiverId;
  final String message;
  final DateTime timestamp;
  final bool isAnonim;
  final String senderRole; // 'siswa' or 'guru'

  ChatMessage({
    this.idChat,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    required this.isAnonim,
    required this.senderRole,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      idChat: int.tryParse(json['id_chat']?.toString() ?? '') ?? 
              int.tryParse(json['id']?.toString() ?? ''),
      senderId: int.tryParse(json['sender_id']?.toString() ?? '') ?? 0,
      receiverId: int.tryParse(json['receiver_id']?.toString() ?? '') ?? 0,
      message: json['message']?.toString() ?? '',
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? 
                 DateTime.tryParse(json['created_at']?.toString() ?? '') ?? 
                 DateTime.now(),
      isAnonim: json['is_anonim'] == 1 || json['is_anonim'] == true || json['is_anonim'] == '1',
      senderRole: json['sender_role']?.toString() ?? 'user',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_chat': idChat,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'is_anonim': isAnonim ? 1 : 0,
      'sender_role': senderRole,
    };
  }
}
