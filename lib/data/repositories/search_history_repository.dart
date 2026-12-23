import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../local/database_helper.dart';

/// Local, privacy-preserving search history stored strictly on-device in userDb.
class SearchHistoryRepository {
  SearchHistoryRepository({Database? userDb})
      : _userDbOverride = userDb;

  final Database? _userDbOverride;
  static const String _historyKey = 'local_search_history_v1';
  static const String _enabledKey = 'local_search_history_enabled_v1';
  static const int maxEntries = 30;

  Database get _db => _userDbOverride ?? DatabaseHelper.instance.userDb;

  Future<bool> isEnabled() async {
    final rows = await _db.query(
      'app_preferences',
      where: 'pref_key = ?',
      whereArgs: [_enabledKey],
      limit: 1,
    );
    if (rows.isEmpty) return true;
    return rows.first['pref_value'] != 'false';
  }

  Future<void> setEnabled(bool enabled) async {
    await _db.insert(
      'app_preferences',
      {'pref_key': _enabledKey, 'pref_value': enabled ? 'true' : 'false'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    if (!enabled) {
      await clearHistory();
    }
  }

  Future<List<String>> getHistory() async {
    final rows = await _db.query(
      'app_preferences',
      where: 'pref_key = ?',
      whereArgs: [_historyKey],
      limit: 1,
    );
    if (rows.isEmpty) return const [];
    final raw = rows.first['pref_value'] as String?;
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> addQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    if (!await isEnabled()) return;

    final current = List<String>.from(await getHistory());
    if (current.isNotEmpty &&
        current.first.toLowerCase() == trimmed.toLowerCase()) {
      return;
    }
    current.removeWhere((e) => e.toLowerCase() == trimmed.toLowerCase());
    current.insert(0, trimmed);
    if (current.length > maxEntries) {
      current.removeRange(maxEntries, current.length);
    }
    await _saveList(current);
  }

  Future<void> removeQuery(String query) async {
    final current = List<String>.from(await getHistory());
    current.removeWhere((e) => e == query);
    await _saveList(current);
  }

  Future<void> clearHistory() async {
    await _db.delete(
      'app_preferences',
      where: 'pref_key = ?',
      whereArgs: [_historyKey],
    );
  }

  Future<void> _saveList(List<String> list) async {
    await _db.insert(
      'app_preferences',
      {'pref_key': _historyKey, 'pref_value': jsonEncode(list)},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

