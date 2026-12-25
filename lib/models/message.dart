class Message {
  const Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.edited = false,
  });

  final String id;
  final String senderId;
  final String text;
  final int sentAt;
  final bool edited;

  Map<String, dynamic> toMap() => {
    'senderId': senderId,
    'text': text,
    'sentAt': sentAt,
    'edited': edited,
  };

  factory Message.fromMap(String id, Map<dynamic, dynamic> map) {
    return Message(
      id: id,
      senderId: (map['senderId'] ?? '').toString(),
      text: (map['text'] ?? '').toString(),
      sentAt: (map['sentAt'] ?? 0) as int,
      edited: map['edited'] == true,
    );
  }
}
