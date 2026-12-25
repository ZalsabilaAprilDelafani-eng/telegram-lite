import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/chat_summary.dart';
import '../models/message.dart';
import '../providers/auth_provider.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar.dart';
import 'chat_page.dart';
import 'users_page.dart';

String _waktu(int ms) {
  final t = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  final hariIni =
      t.year == now.year && t.month == now.month && t.day == now.day;
  if (hariIni) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
  final d = t.day.toString().padLeft(2, '0');
  final mo = t.month.toString().padLeft(2, '0');
  return '$d/$mo';
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!;
    final namaSaya = (me.displayName?.isNotEmpty ?? false)
        ? me.displayName!
        : (me.email ?? 'Pengguna');
    final service = ChatService();

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 16, 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Chat',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Halo, $namaSaya',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Akun',
                    onSelected: (v) {
                      if (v == 'keluar') {
                        context.read<AuthProvider>().logout();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem<String>(
                        enabled: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaSaya,
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              me.email ?? '',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem<String>(
                        value: 'keluar',
                        child: Row(
                          children: [
                            Icon(Icons.logout_rounded, size: 20),
                            SizedBox(width: 12),
                            Text('Keluar'),
                          ],
                        ),
                      ),
                    ],
                    child: Avatar(name: namaSaya, radius: 22),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                child: StreamBuilder<List<ChatSummary>>(
                  stream: service.watchChats(me.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Gagal memuat daftar chat.'),
                      );
                    }
                    final chats = snapshot.data ?? [];
                    if (chats.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: AppColors.sky.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 40,
                                  color: AppColors.laut,
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Belum ada percakapan',
                                style: TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Cari teman dan kirim pesan pertamamu.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.muted),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(180, 48),
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const UsersPage(),
                                  ),
                                ),
                                child: const Text('Mulai chat'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 96),
                      itemCount: chats.length,
                      itemBuilder: (context, i) => _ChatTile(
                        key: ValueKey(chats[i].chatId),
                        chat: chats[i],
                        service: service,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.laut,
        foregroundColor: Colors.white,
        elevation: 2,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const UsersPage()),
        ),
        icon: const Icon(Icons.edit_rounded),
        label: const Text(
          'Chat baru',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Satu baris di daftar chat. Pesan terakhirnya dibaca langsung dari
/// ruang chat, jadi selalu sama dengan yang terlihat di dalam chat.
class _ChatTile extends StatefulWidget {
  const _ChatTile({super.key, required this.chat, required this.service});

  final ChatSummary chat;
  final ChatService service;

  @override
  State<_ChatTile> createState() => _ChatTileState();
}

class _ChatTileState extends State<_ChatTile> {
  late final Stream<Message?> _stream = widget.service.watchLastMessage(
    widget.chat.chatId,
  );

  @override
  Widget build(BuildContext context) {
    final c = widget.chat;

    return StreamBuilder<Message?>(
      stream: _stream,
      builder: (context, snapshot) {
        final menunggu = snapshot.connectionState == ConnectionState.waiting;
        final pesan = snapshot.data;

        // Semua pesan sudah dihapus: percakapan disembunyikan.
        if (!menunggu && pesan == null) {
          return const SizedBox.shrink();
        }

        final teks = pesan?.text ?? c.lastMessage;
        final waktu = pesan?.sentAt ?? c.updatedAt;

        return Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 6,
              ),
              leading: Avatar(name: c.otherName, radius: 26),
              title: Text(
                c.otherName,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                teks,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted),
              ),
              trailing: Text(
                _waktu(waktu),
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatPage(
                    otherUser: AppUser(
                      uid: c.otherUid,
                      name: c.otherName,
                      email: '',
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1, indent: 86, color: AppColors.line),
          ],
        );
      },
    );
  }
}
