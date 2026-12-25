import 'package:firebase_database/firebase_database.dart';

import '../models/app_user.dart';

class UserService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  Future<void> simpanProfil(AppUser user) async {
    await _database.ref('users/${user.uid}').set(user.toMap());
  }

  Stream<List<AppUser>> watchUsers() {
    return _database.ref('users').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return <AppUser>[];

      final data = Map<dynamic, dynamic>.from(value as Map);
      final list = data.entries.map((entry) {
        return AppUser.fromMap(
          entry.key.toString(),
          Map<dynamic, dynamic>.from(entry.value as Map),
        );
      }).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }
}
