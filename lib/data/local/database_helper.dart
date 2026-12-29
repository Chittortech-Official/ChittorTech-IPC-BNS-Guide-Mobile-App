import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';

/// Manages two strictly isolated SQLite databases:
/// 1. [legalDb] — Read-only bundled/updatable legal reference database.
/// 2. [userDb]  — Private local database for bookmarks, folders, notes, and recents.
///
/// Dataset updates ONLY touch [legalDb] via atomic swap + rollback,
/// guaranteeing personal notes and bookmarks are never lost or overwritten.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _legalDb;
  Database? _userDb;
  String? _legalDbPath;

  Database get legalDb {
    final db = _legalDb;
    if (db == null) {
      throw StateError('Legal database has not been initialized.');
    }
    return db;
  }

  Database get userDb {
    final db = _userDb;
    if (db == null) {
      throw StateError('User local database has not been initialized.');
    }
    return db;
  }

  bool get isInitialized => _legalDb != null && _userDb != null;

  Future<void> initialize() async {
    if (isInitialized) return;

    final docsDir = await getApplicationDocumentsDirectory();
    _legalDbPath = p.join(docsDir.path, AppConstants.activeLegalRefDbFileName);
    final userDbPath = p.join(docsDir.path, AppConstants.userLocalDbFileName);

    await _ensureBundledLegalDbCopied(_legalDbPath!);
    _legalDb = await openDatabase(_legalDbPath!, readOnly: true);
    _userDb = await _openUserLocalDb(userDbPath);
  }

  /// Test-only initializer allowing isolated in-memory or temp-file databases.
  Future<void> initializeForTesting({
    required Database legalDatabase,
    required Database userDatabase,
    String? legalDbPath,
  }) async {
    _legalDb = legalDatabase;
    _userDb = userDatabase;
    _legalDbPath = legalDbPath;
  }

  Future<void> _ensureBundledLegalDbCopied(String targetPath) async {
    final file = File(targetPath);
    final hashFile = File('$targetPath.sha256');
    final data = await rootBundle.load(AppConstants.activeLegalDbAsset);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final assetDigest = sha256.convert(bytes).toString();
    if (await file.exists() &&
        await file.length() == bytes.length &&
        await hashFile.exists() &&
        (await hashFile.readAsString()).trim() == assetDigest) {
      return;
    }

    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
    await hashFile.writeAsString(assetDigest, flush: true);
  }

  Future<Database> _openUserLocalDb(String path) async {
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await createUserLocalSchema(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS user_preferences (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        }
      },
    );
  }

  /// Public so tests can initialize an identical user-local schema.
  static Future<void> createUserLocalSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmark_folders (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmarks (
        section_id TEXT PRIMARY KEY,
        folder_id TEXT REFERENCES bookmark_folders(id) ON DELETE SET NULL,
        personal_note TEXT NOT NULL DEFAULT '',
        is_pinned INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS recent_sections (
        section_id TEXT PRIMARY KEY,
        viewed_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS recent_searches (
        query TEXT PRIMARY KEY,
        searched_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_preferences (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// Atomically replaces [legalDb] with a verified update bundle.
  /// Verifies SHA-256 checksum, SQLite integrity, and schema compatibility.
  /// Rolls back automatically on any failure without affecting [userDb].
  Future<bool> applyAtomicLegalUpdate({
    required Uint8List newDbBytes,
    required String expectedSha256,
  }) async {
    final targetPath = _legalDbPath;
    if (targetPath == null) return false;

    final actualHash = sha256.convert(newDbBytes).toString();
    if (actualHash.toLowerCase() != expectedSha256.toLowerCase()) {
      return false;
    }

    final stagingPath = '$targetPath.staging';
    final backupPath = '$targetPath.bak';
    final stagingFile = File(stagingPath);
    final targetFile = File(targetPath);
    final backupFile = File(backupPath);

    Database? testDb;
    try {
      await stagingFile.writeAsBytes(newDbBytes, flush: true);

      // Verify SQLite integrity & required metadata table before swapping.
      testDb = await openDatabase(stagingPath, readOnly: true);
      final integrity = await testDb.rawQuery('PRAGMA integrity_check');
      final isOk = integrity.isNotEmpty && integrity.first.values.first == 'ok';
      if (!isOk) {
        await testDb.close();
        await stagingFile.delete();
        return false;
      }

      int schemaVer = 0;
      final metaTables = await testDb.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('dataset_meta', 'dataset_metadata')",
      );
      final tableNames = metaTables.map((r) => r['name'] as String).toSet();
      if (tableNames.contains('dataset_meta')) {
        final rows = await testDb.query(
          'dataset_meta',
          where: 'meta_key = ?',
          whereArgs: ['schema_version'],
        );
        if (rows.isNotEmpty) {
          schemaVer = int.tryParse(rows.first['meta_value'].toString()) ?? 0;
        }
      } else if (tableNames.contains('dataset_metadata')) {
        final rows = await testDb.query(
          'dataset_metadata',
          where: 'key = ?',
          whereArgs: ['schema_version'],
        );
        if (rows.isNotEmpty) {
          schemaVer = int.tryParse(rows.first['value'].toString()) ?? 0;
        }
      }
      if (schemaVer < AppConstants.minSchemaVersion) {
        await testDb.close();
        await stagingFile.delete();
        return false;
      }
      await testDb.close();
      testDb = null;

      // Close active legal DB, back up current, swap staging -> target.
      await _legalDb?.close();
      _legalDb = null;

      if (await targetFile.exists()) {
        if (await backupFile.exists()) await backupFile.delete();
        await targetFile.rename(backupPath);
      }
      await stagingFile.rename(targetPath);

      _legalDb = await openDatabase(targetPath, readOnly: true);
      if (await backupFile.exists()) await backupFile.delete();
      return true;
    } catch (_) {
      await testDb?.close();
      if (await stagingFile.exists()) {
        await stagingFile.delete();
      }
      if (!await targetFile.exists() && await backupFile.exists()) {
        await backupFile.rename(targetPath);
      }
      _legalDb ??= await openDatabase(targetPath, readOnly: true);
      return false;
    }
  }

  Future<void> close() async {
    await _legalDb?.close();
    await _userDb?.close();
    _legalDb = null;
    _userDb = null;
  }
}

