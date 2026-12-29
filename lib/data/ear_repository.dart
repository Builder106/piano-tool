import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/ear_training.dart';

/// Keeps what the learner's ear knows, on this device.
class EarRepository {
  static const _key = 'ear.memory';

  Future<Map<int, EarMemory>> read() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return {};
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          int.parse(key): EarMemory.fromJson(value as Map<String, dynamic>),
      };
    } on Object {
      // Unreadable memory is no memory: the ladder starts again.
      return {};
    }
  }

  Future<void> save(Map<int, EarMemory> memory) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        for (final MapEntry(:key, :value) in memory.entries)
          '$key': value.toJson(),
      }),
    );
  }
}

final earRepositoryProvider = Provider((ref) => EarRepository());
