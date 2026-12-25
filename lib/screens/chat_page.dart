import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/message.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.otherUser});

  final AppUser otherUser;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _service = ChatService();
  final _input = TextEditingController();
  final _me = FirebaseAuth.instance.currentUser!;

  late final String _chatId = _service.chatId(_me.uid, widget.otherUser.uid);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _tampilkanError(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _kirim() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    try {
      await _service.kirimPesan(
        myUid: _me.uid,
        myName: _me.displayName ?? _me.email ?? 'Pengguna',
        otherUid: widget.otherUser.uid,
        otherName: widget.otherUser.name,
        text: text,
      );
    } catch (e) {
      _tampilkanError('Pesan gagal dikirim: $e');
    }
  }

  Future<void> _hapus(Message m) async {
    try {
      await _service.hapusPesan(_chatId, m.id);
    } catch (e) {
      _tampilkanError('Gagal menghapus pesan: $e');
    }
  }

  Future<void> _ubah(Message m, String teksBaru) async {
    try {
      await _service.ubahPesan(_chatId, m.id, teksBaru);
    } catch (e) {
      _tampilkanError('Gagal mengubah pesan: $e');
    }
  }

  void _menuPesan(Message m) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Ubah pesan'),
              onTap: () {
                Navigator.pop(context);
                _dialogUbah(m);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Hapus pesan'),
              onTap: () {
                Navigator.pop(context);
                _hapus(m);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _dialogUbah(Message m) {
    final controller = TextEditingController(text: m.text);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah pesan'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final baru = controller.text.trim();
              Navigator.pop(dialogContext);
              if (baru.isNotEmpty && baru != m.text) {
                _ubah(m, baru);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  String _jam(int ms) {
    final t = DateTime.fromMillisecondsSinceEpoch(ms);
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Avatar(name: widget.otherUser.name, radius: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.otherUser.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Message>>(
              stream: _service.watchMessages(_chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Gagal memuat pesan.'));
                }
                final pesan = (snapshot.data ?? []).reversed.toList();
                if (pesan.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Avatar(name: widget.otherUser.name, radius: 36),
                        const SizedBox(height: 14),
                        const Text(
                          'Belum ada pesan',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Kirim sapaan pertamamu.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  itemCount: pesan.length,
                  itemBuilder: (context, i) {
                    final m = pesan[i];
                    final mine = m.senderId == _me.uid;
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: GestureDetector(
                        onLongPress: mine ? () => _menuPesan(m) : null,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.76,
                          ),
                          decoration: BoxDecoration(
                            color: mine ? AppColors.laut : Colors.white,
                            border: mine
                                ? null
                                : Border.all(color: AppColors.line),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(mine ? 18 : 4),
                              bottomRight: Radius.circular(mine ? 4 : 18),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                m.text,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: mine ? Colors.white : AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${m.edited ? 'diubah, ' : ''}${_jam(m.sentAt)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: mine
                                      ? Colors.white70
                                      : AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        onSubmitted: (_) => _kirim(),
                        textInputAction: TextInputAction.send,
                        decoration: InputDecoration(
                          hintText: 'Tulis pesan',
                          fillColor: AppColors.paper,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(26),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(26),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(26),
                            borderSide: const BorderSide(
                              color: AppColors.laut,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _kirim,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.laut,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
