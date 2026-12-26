import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/download_item.dart';
import '../models/playlist_model.dart';

class StorageService {
  static const _keyDownloads = 'el3almey_downloads_v1';
  static const _keyPlaylists = 'el3almey_playlists_v1';
  static const _keySettings = 'el3almey_settings_v1';

  Future<List<DownloadItem>?> loadDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyDownloads);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => DownloadItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDownloads(List<DownloadItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_keyDownloads, encoded);
  }

  Future<List<PlaylistModel>?> loadPlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyPlaylists);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PlaylistModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> savePlaylists(List<PlaylistModel> playlists) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(playlists.map((e) => e.toJson()).toList());
    await prefs.setString(_keyPlaylists, encoded);
  }

  Future<AppSettings?> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keySettings);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }

  String exportBackupJson({
    required List<DownloadItem> downloads,
    required List<PlaylistModel> playlists,
    required AppSettings settings,
  }) {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'El3Almey Download Manager',
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'downloads': downloads.map((e) => e.toJson()).toList(),
      'playlists': playlists.map((e) => e.toJson()).toList(),
    });
  }
}
