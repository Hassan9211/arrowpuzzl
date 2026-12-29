import 'dart:io';
import 'package:flutter/foundation.dart';

/// Game progress save/load — koi external package nahi.
/// Android/iOS pe app-specific cache directory mein file save hoti hai.
/// Web pe SharedPreferences ka fallback nahi hai to in-memory rakha jata hai.
class SaveService {
  static const _fileName = 'arrow_save.txt';
  static const _keyHighest = 'highest';

  static SaveService? _instance;

  int _highestMission = 1;

  SaveService._();

  static Future<SaveService> getInstance() async {
    if (_instance == null) {
      _instance = SaveService._();
      await _instance!._load();
    }
    return _instance!;
  }

  int get highestMission => _highestMission;

  Future<void> onMissionComplete(int completedMission) async {
    final next = completedMission + 1;
    if (next > _highestMission) {
      _highestMission = next;
      await _save();
    }
  }

  Future<void> resetProgress() async {
    _highestMission = 1;
    await _save();
  }

  // ---- File helpers ----

  Future<File?> _getFile() async {
    try {
      if (kIsWeb) return null;
      // Temp directory — Android/iOS dono pe available, koi extra package nahi
      final dir = Directory.systemTemp;
      return File('${dir.path}/$_fileName');
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    try {
      final file = await _getFile();
      if (file == null || !await file.exists()) return;
      final lines = await file.readAsLines();
      for (final line in lines) {
        final parts = line.split('=');
        if (parts.length == 2 && parts[0].trim() == _keyHighest) {
          _highestMission = int.tryParse(parts[1].trim()) ?? 1;
        }
      }
    } catch (e) {
      debugPrint('SaveService load error: $e');
    }
  }

  Future<void> _save() async {
    try {
      final file = await _getFile();
      if (file == null) return;
      await file.writeAsString('$_keyHighest=$_highestMission\n');
    } catch (e) {
      debugPrint('SaveService save error: $e');
    }
  }
}
