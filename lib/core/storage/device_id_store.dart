import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class DeviceIdStore {
  static const _key = 'anonymous_device_id';

  Future<String> getOrCreate() async {
    final preferences = await SharedPreferences.getInstance();
    final existing = preferences.getString(_key);
    if (existing?.isNotEmpty == true) return existing!;
    final random = Random.secure();
    final id = 'android-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${random.nextInt(1 << 32).toRadixString(36)}';
    await preferences.setString(_key, id);
    return id;
  }
}
