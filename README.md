# Telegram Lite

Aplikasi chat sederhana sebagai versi ringan (Lite) dari **Telegram**.
Project UAS Aplikasi Mobile 2, dibuat dengan Flutter dan Firebase.

**Aplikasi rujukan (Play Store):** https://play.google.com/store/apps/details?id=org.telegram.messenger

## Fitur

- Daftar dan login dengan **Email/Password** (Firebase Authentication)
- Login dengan **Google** (Firebase Authentication + `google_sign_in`)
- Daftar semua pengguna terdaftar dan pencarian berdasarkan nama atau email
- Chat pribadi secara **realtime** (Firebase Realtime Database)
- Daftar percakapan lengkap dengan pesan terakhir dan waktu
- Ubah dan hapus pesan milik sendiri (tahan lama pada pesan)
- Aturan keamanan database: pesan hanya bisa dibaca oleh dua orang yang berchat

## Teknologi

- Flutter dan Dart
- Firebase Authentication
- Firebase Realtime Database
- Provider (state management)
- google_sign_in, google_fonts

## Struktur database

```
users/{uid}                  -> name, email
userChats/{uid}/{chatId}     -> otherUid, otherName, lastMessage, updatedAt
messages/{chatId}/{msgId}    -> senderId, text, sentAt, edited
```

`chatId` dibuat dari dua UID yang diurutkan lalu digabung dengan `_`,
sehingga dua orang selalu berada di ruang chat yang sama.

## Struktur kode

```
lib/
  models/      AppUser, Message, ChatSummary
  providers/   AuthProvider
  services/    AuthService, UserService, ChatService
  screens/     AuthGate, Login, Register, Home, Users, Chat
  theme/       AppTheme
  widgets/     Avatar
```

## Cara menjalankan

1. Pasang Flutter, lalu jalankan `flutter pub get`
2. Hubungkan ke project Firebase sendiri dengan `flutterfire configure`
3. Aktifkan **Email/Password** dan **Google** di Firebase Authentication
4. Buat **Realtime Database**, lalu pasang aturan keamanan
5. Daftarkan SHA-1 dan SHA-256 di Firebase agar login Google berjalan di Android
6. Jalankan `flutter run`

## Membuat APK

```
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Batasan

- Hanya chat teks pribadi (belum ada grup, gambar, atau notifikasi)
- Pencarian pengguna menampilkan email pengguna lain

## Pembuat

Zalsabila April Delafani