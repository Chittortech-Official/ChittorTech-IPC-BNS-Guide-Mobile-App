import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../core/l10n/app_strings.dart';

class SavedCollection {
  final String id;
  final String nameEn;
  final String nameHi;
  final bool isDefault;
  final int createdAt;

  const SavedCollection({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.isDefault,
    required this.createdAt,
  });

  String localizedName(AppLanguage lang) =>
      lang == AppLanguage.hi && nameHi.isNotEmpty ? nameHi : nameEn;

  factory SavedCollection.fromMap(Map<String, dynamic> map) {
    return SavedCollection(
      id: map['id'] as String,
      nameEn: map['name_en'] as String,
      nameHi: map['name_hi'] as String? ?? '',
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      createdAt: map['created_at'] as int? ?? 0,
    );
  }
}

class SavedBookmark {
  final int id;
  final String sectionId;
  final String actCode;
  final String sectionNumber;
  final String collectionId;
  final int createdAt;

  const SavedBookmark({
    required this.id,
    required this.sectionId,
    required this.actCode,
    required this.sectionNumber,
    required this.collectionId,
    required this.createdAt,
  });

  factory SavedBookmark.fromMap(Map<String, dynamic> map) {
    return SavedBookmark(
      id: map['id'] as int,
      sectionId: map['section_id'] as String,
      actCode: map['act_code'] as String,
      sectionNumber: map['section_number'] as String,
      collectionId: map['collection_id'] as String,
      createdAt: map['created_at'] as int? ?? 0,
    );
  }
}

/// Separate offline SQLite repository for user-saved sections & collections.
/// Never modifies the production legal database.
class SavedSectionsRepository {
  SavedSectionsRepository._();
  static final SavedSectionsRepository instance = SavedSectionsRepository._();

  static const String _dbName = 'chittortech_user_saved.db';
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE saved_collections (
            id TEXT PRIMARY KEY,
            name_en TEXT NOT NULL,
            name_hi TEXT NOT NULL DEFAULT '',
            is_default INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE saved_bookmarks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            section_id TEXT NOT NULL,
            act_code TEXT NOT NULL,
            section_number TEXT NOT NULL,
            collection_id TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            UNIQUE(section_id, collection_id)
          )
        ''');
        final now = DateTime.now().millisecondsSinceEpoch;
        const defaults = [
          ('all', 'All Saved Sections', 'सभी सहेजी गई धाराएँ', 1),
          ('investigation', 'Investigation', 'अन्वेषण', 1),
          ('cybercrime', 'Cybercrime', 'साइबर अपराध', 1),
          ('traffic', 'Traffic Offences', 'यातायात अपराध', 1),
          ('frequent', 'Frequently Used', 'अक्सर उपयोग की जाने वाली', 1),
        ];
        for (final d in defaults) {
          await db.insert('saved_collections', {
            'id': d.$1,
            'name_en': d.$2,
            'name_hi': d.$3,
            'is_default': d.$4,
            'created_at': now,
          });
        }
      },
    );
    return _db!;
  }

  Future<List<SavedCollection>> getCollections() async {
    final db = await database;
    final rows = await db.query(
      'saved_collections',
      orderBy: 'is_default DESC, created_at ASC',
    );
    return rows.map(SavedCollection.fromMap).toList();
  }

  Future<SavedCollection> createCollection(String name) async {
    final db = await database;
    final trimmed = name.trim();
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = 'custom_$now';
    await db.insert('saved_collections', {
      'id': id,
      'name_en': trimmed,
      'name_hi': trimmed,
      'is_default': 0,
      'created_at': now,
    });
    return SavedCollection(
      id: id,
      nameEn: trimmed,
      nameHi: trimmed,
      isDefault: false,
      createdAt: now,
    );
  }

  Future<void> renameCollection(String id, String newName) async {
    final db = await database;
    final trimmed = newName.trim();
    await db.update(
      'saved_collections',
      {'name_en': trimmed, 'name_hi': trimmed},
      where: 'id = ? AND is_default = 0',
      whereArgs: [id],
    );
  }

  Future<void> deleteCollection(String id) async {
    final db = await database;
    await db.delete(
      'saved_bookmarks',
      where: 'collection_id = ?',
      whereArgs: [id],
    );
    await db.delete(
      'saved_collections',
      where: 'id = ? AND is_default = 0',
      whereArgs: [id],
    );
  }

  Future<List<SavedBookmark>> getBookmarks({String? collectionId}) async {
    final db = await database;
    final rows = await db.query(
      'saved_bookmarks',
      where: collectionId != null && collectionId != 'all'
          ? 'collection_id = ?'
          : null,
      whereArgs: collectionId != null && collectionId != 'all'
          ? [collectionId]
          : null,
      orderBy: 'created_at DESC',
    );
    return rows.map(SavedBookmark.fromMap).toList();
  }

  Future<void> addBookmark({
    required String sectionId,
    required String actCode,
    required String sectionNumber,
    required String collectionId,
  }) async {
    final db = await database;
    await db.insert(
      'saved_bookmarks',
      {
        'section_id': sectionId,
        'act_code': actCode,
        'section_number': sectionNumber,
        'collection_id': collectionId,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeBookmark({
    required String sectionId,
    String? collectionId,
  }) async {
    final db = await database;
    if (collectionId != null && collectionId != 'all') {
      await db.delete(
        'saved_bookmarks',
        where: 'section_id = ? AND collection_id = ?',
        whereArgs: [sectionId, collectionId],
      );
    } else {
      await db.delete(
        'saved_bookmarks',
        where: 'section_id = ?',
        whereArgs: [sectionId],
      );
    }
  }
}

class SavedSectionsState {
  final List<SavedCollection> collections;
  final List<SavedBookmark> bookmarks;
  final bool loading;

  const SavedSectionsState({
    this.collections = const [],
    this.bookmarks = const [],
    this.loading = true,
  });

  bool isSaved(String sectionId) =>
      bookmarks.any((b) => b.sectionId == sectionId);

  Set<String> collectionIdsFor(String sectionId) => bookmarks
      .where((b) => b.sectionId == sectionId)
      .map((b) => b.collectionId)
      .toSet();
}

class SavedSectionsNotifier extends StateNotifier<SavedSectionsState> {
  SavedSectionsNotifier() : super(const SavedSectionsState()) {
    refresh();
  }

  final _repo = SavedSectionsRepository.instance;

  Future<void> refresh() async {
    final cols = await _repo.getCollections();
    final bms = await _repo.getBookmarks();
    state = SavedSectionsState(
      collections: cols,
      bookmarks: bms,
      loading: false,
    );
  }

  Future<void> addBookmark({
    required String sectionId,
    required String actCode,
    required String sectionNumber,
    required String collectionId,
  }) async {
    await _repo.addBookmark(
      sectionId: sectionId,
      actCode: actCode,
      sectionNumber: sectionNumber,
      collectionId: collectionId,
    );
    await refresh();
  }

  Future<void> removeBookmark({
    required String sectionId,
    String? collectionId,
  }) async {
    await _repo.removeBookmark(
      sectionId: sectionId,
      collectionId: collectionId,
    );
    await refresh();
  }

  Future<SavedCollection> createCollection(String name) async {
    final col = await _repo.createCollection(name);
    await refresh();
    return col;
  }

  Future<void> renameCollection(String id, String newName) async {
    await _repo.renameCollection(id, newName);
    await refresh();
  }

  Future<void> deleteCollection(String id) async {
    await _repo.deleteCollection(id);
    await refresh();
  }
}

final savedSectionsProvider =
    StateNotifierProvider<SavedSectionsNotifier, SavedSectionsState>(
  (ref) => SavedSectionsNotifier(),
);

