class BookmarkFolder {
  const BookmarkFolder({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String createdAt;

  factory BookmarkFolder.fromMap(Map<String, Object?> map) {
    return BookmarkFolder(
      id: map['id'] as String,
      name: map['name'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}

class BookmarkItem {
  const BookmarkItem({
    required this.sectionId,
    this.folderId,
    this.personalNote = '',
    this.isPinned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String sectionId;
  final String? folderId;
  final String personalNote;
  final bool isPinned;
  final String createdAt;
  final String updatedAt;

  BookmarkItem copyWith({
    String? folderId,
    bool clearFolder = false,
    String? personalNote,
    bool? isPinned,
    String? updatedAt,
  }) {
    return BookmarkItem(
      sectionId: sectionId,
      folderId: clearFolder ? null : (folderId ?? this.folderId),
      personalNote: personalNote ?? this.personalNote,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory BookmarkItem.fromMap(Map<String, Object?> map) {
    return BookmarkItem(
      sectionId: map['section_id'] as String,
      folderId: map['folder_id'] as String?,
      personalNote: (map['personal_note'] as String?) ?? '',
      isPinned: ((map['is_pinned'] as int?) ?? 0) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class RecentSectionEntry {
  const RecentSectionEntry({
    required this.sectionId,
    required this.viewedAt,
  });

  final String sectionId;
  final String viewedAt;

  factory RecentSectionEntry.fromMap(Map<String, Object?> map) {
    return RecentSectionEntry(
      sectionId: map['section_id'] as String,
      viewedAt: map['viewed_at'] as String,
    );
  }
}

