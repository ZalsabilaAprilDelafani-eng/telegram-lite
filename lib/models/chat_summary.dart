class ChatSummary {
  const ChatSummary({
    required this.chatId,
    required this.otherUid,
    required this.otherName,
    required this.lastMessage,
    required this.updatedAt,
  });

  final String chatId;
  final String otherUid;
  final String otherName;
  final String lastMessage;
  final int updatedAt;

  factory ChatSummary.fromMap(String chatId, Map<dynamic, dynamic> map) {
    return ChatSummary(
      chatId: chatId,
      otherUid: (map['otherUid'] ?? '').toString(),
      otherName: (map['otherName'] ?? '').toString(),
      lastMessage: (map['lastMessage'] ?? '').toString(),
      updatedAt: (map['updatedAt'] ?? 0) as int,
    );
  }
}
