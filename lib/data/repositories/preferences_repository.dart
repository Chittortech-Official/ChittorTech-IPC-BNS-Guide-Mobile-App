import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/l10n/app_strings.dart';
import '../local/database_helper.dart';

/// Persists local UI preferences (language and theme mode) in user_local.db.
class PreferencesRepository {
  PreferencesRepository({Database? userDb}) : _overrideDb = userDb;

  final Database? _overrideDb;

  Database get _db => _overrideDb ?? DatabaseHelper.instance.userDb;

  Future<AppLanguage> getLanguage() async {
    final rows = await _db.query(
      'user_preferences',
      where: 'key = ?',
      whereArgs: ['language'],
      limit: 1,
    );
    if (rows.isEmpty) return AppLanguage.en;
    return rows.first['value'] == 'hi' ? AppLanguage.hi : AppLanguage.en;
  }

  Future<void> setLanguage(AppLanguage lang) async {
    await _db.insert(
      'user_preferences',
      {'key': 'language', 'value': lang == AppLanguage.hi ? 'hi' : 'en'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<ThemeMode> getThemeMode() async {
    final rows = await _db.query(
      'user_preferences',
      where: 'key = ?',
      whereArgs: ['theme_mode'],
      limit: 1,
    );
    if (rows.isEmpty) return ThemeMode.system;
    return switch (rows.first['value']) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final val = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _db.insert(
      'user_preferences',
      {'key': 'theme_mode', 'value': val},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

