import 'package:firebase_database/firebase_database.dart';

import '../models/chat_summary.dart';
import '../models/message.dart';

class ChatService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  /// Dua UID diurutkan lalu digabung, jadi dua orang selalu satu ruang.
  String chatId(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Stream<List<ChatSummary>> watchChats(String myUid) {
    return _database.ref('userChats/$myUid').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return <ChatSummary>[];

      final data = Map<dynamic, dynamic>.from(value as Map);
      final list = data.entries.map((e) {
        return ChatSummary.fromMap(
          e.key.toString(),
          Map<dynamic, dynamic>.from(e.value as Map),
        );
      }).toList();
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    });
  }

  /// Pesan terakhir yang masih ada di ruang chat (null kalau sudah kosong).
  Stream<Message?> watchLastMessage(String chatId) {
    return _database
        .ref('messages/$chatId')
        .orderByChild('sentAt')
        .limitToLast(1)
        .onValue
        .map((event) {
          final value = event.snapshot.value;
          if (value == null) return null;

          final data = Map<dynamic, dynamic>.from(value as Map);
          final e = data.entries.first;
          return Message.fromMap(
            e.key.toString(),
            Map<dynamic, dynamic>.from(e.value as Map),
          );
        });
  }

  Stream<List<Message>> watchMessages(String chatId) {
    return _database.ref('messages/$chatId').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return <Message>[];

      final data = Map<dynamic, dynamic>.from(value as Map);
      final list = data.entries.map((e) {
        return Message.fromMap(
          e.key.toString(),
          Map<dynamic, dynamic>.from(e.value as Map),
        );
      }).toList();
      list.sort((a, b) => a.sentAt.compareTo(b.sentAt));
      return list;
    });
  }

  Future<void> kirimPesan({
    required String myUid,
    required String myName,
    required String otherUid,
    required String otherName,
    required String text,
  }) async {
    final id = chatId(myUid, otherUid);
    final now = DateTime.now().millisecondsSinceEpoch;

    final ref = _database.ref('messages/$id').push();
    await ref.set(
      Message(id: ref.key!, senderId: myUid, text: text, sentAt: now).toMap(),
    );

    // Ringkasan untuk daftar chat.
    await _database.ref().update({
      'userChats/$myUid/$id': {
        'otherUid': otherUid,
        'otherName': otherName,
        'lastMessage': text,
        'updatedAt': now,
      },
      'userChats/$otherUid/$id': {
        'otherUid': myUid,
        'otherName': myName,
        'lastMessage': text,
        'updatedAt': now,
      },
    });
  }

  Future<void> ubahPesan(String chatId, String msgId, String text) async {
    await _database.ref('messages/$chatId/$msgId').update({
      'text': text,
      'edited': true,
    });
  }

  Future<void> hapusPesan(String chatId, String msgId) async {
    await _database.ref('messages/$chatId/$msgId').remove();
  }
}
