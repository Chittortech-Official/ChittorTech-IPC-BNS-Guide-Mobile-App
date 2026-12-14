import 'package:sqflite/sqflite.dart';
import '../local/database_helper.dart';
import '../models/bookmark_models.dart';

class BookmarkRepository {
  BookmarkRepository({Database? userDb}) : _overrideDb = userDb;

  final Database? _overrideDb;

  Database get _db => _overrideDb ?? DatabaseHelper.instance.userDb;

  Future<List<BookmarkFolder>> getFolders() async {
    final rows = await _db.query('bookmark_folders', orderBy: 'name ASC');
    return rows.map(BookmarkFolder.fromMap).toList();
  }

  Future<BookmarkFolder> createFolder(String name) async {
    final now = DateTime.now().toIso8601String();
    final id = 'fld_${DateTime.now().microsecondsSinceEpoch}';
    await _db.insert('bookmark_folders', {
      'id': id,
      'name': name.trim(),
      'created_at': now,
    });
    return BookmarkFolder(id: id, name: name.trim(), createdAt: now);
  }

  Future<void> deleteFolder(String folderId) async {
    await _db.update(
      'bookmarks',
      {'folder_id': null},
      where: 'folder_id = ?',
      whereArgs: [folderId],
    );
    await _db.delete('bookmark_folders', where: 'id = ?', whereArgs: [folderId]);
  }

  Future<List<BookmarkItem>> getBookmarks() async {
    final rows = await _db.query(
      'bookmarks',
      orderBy: 'is_pinned DESC, updated_at DESC',
    );
    return rows.map(BookmarkItem.fromMap).toList();
  }

  Future<BookmarkItem?> getBookmark(String sectionId) async {
    final rows = await _db.query(
      'bookmarks',
      where: 'section_id = ?',
      whereArgs: [sectionId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BookmarkItem.fromMap(rows.first);
  }

  Future<void> saveBookmark(BookmarkItem item) async {
    await _db.insert(
      'bookmarks',
      {
        'section_id': item.sectionId,
        'folder_id': item.folderId,
        'personal_note': item.personalNote,
        'is_pinned': item.isPinned ? 1 : 0,
        'created_at': item.createdAt,
        'updated_at': item.updatedAt,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> toggleBookmark(String sectionId) async {
    final existing = await getBookmark(sectionId);
    if (existing != null) {
      await _db.delete('bookmarks', where: 'section_id = ?', whereArgs: [sectionId]);
    } else {
      final now = DateTime.now().toIso8601String();
      await saveBookmark(
        BookmarkItem(
          sectionId: sectionId,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  Future<void> removeBookmark(String sectionId) async {
    await _db.delete('bookmarks', where: 'section_id = ?', whereArgs: [sectionId]);
  }

  Future<void> recordRecentSection(String sectionId) async {
    final now = DateTime.now().toIso8601String();
    await _db.insert(
      'recent_sections',
      {'section_id': sectionId, 'viewed_at': now},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<RecentSectionEntry>> getRecentSections({int limit = 10}) async {
    final rows = await _db.query(
      'recent_sections',
      orderBy: 'viewed_at DESC',
      limit: limit,
    );
    return rows.map(RecentSectionEntry.fromMap).toList();
  }
}

