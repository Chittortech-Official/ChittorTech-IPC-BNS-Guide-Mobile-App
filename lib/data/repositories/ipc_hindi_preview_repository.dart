import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class IpcHindiPreviewRecord {
  final String sectionId;
  final String sectionNumber;
  final String sectionNumberHi;
  final String chapterNumber;
  final String chapterTitleHi;
  final String titleHi;
  final String legalTextHi;
  final String amendmentNotesHi;
  final String repealedInfoHi;
  final bool isRepealedProvision;
  final String verificationStatus;
  final List<int> pdfPages;

  const IpcHindiPreviewRecord({
    required this.sectionId,
    required this.sectionNumber,
    required this.sectionNumberHi,
    required this.chapterNumber,
    required this.chapterTitleHi,
    required this.titleHi,
    required this.legalTextHi,
    required this.amendmentNotesHi,
    required this.repealedInfoHi,
    required this.isRepealedProvision,
    required this.verificationStatus,
    required this.pdfPages,
  });

  factory IpcHindiPreviewRecord.fromJson(Map<String, dynamic> json) {
    String cleanArtifacts(String text) {
      return text
          .replaceAll(RegExp(r'\n?\*\s*\*\s*\*\s*\*\s*\*'), '')
          .replaceAll(RegExp(r'\n{3,}'), '\n\n')
          .trim();
    }

    return IpcHindiPreviewRecord(
      sectionId: json['section_id'] as String? ?? '',
      sectionNumber: json['section_number'] as String? ?? '',
      sectionNumberHi: json['section_number_hi'] as String? ?? '',
      chapterNumber: json['chapter_number'] as String? ?? '',
      chapterTitleHi: json['chapter_title_hi'] as String? ?? '',
      titleHi: json['title_hi'] as String? ?? '',
      legalTextHi: cleanArtifacts(json['legal_text_hi'] as String? ?? ''),
      amendmentNotesHi: (json['amendment_notes_hi'] as String? ?? '').trim(),
      repealedInfoHi: cleanArtifacts(json['repealed_info_hi'] as String? ?? ''),
      isRepealedProvision: json['is_repealed_provision'] as bool? ?? false,
      verificationStatus:
          json['verification_status'] as String? ?? 'pending_legal_review',
      pdfPages: (json['pdf_pages'] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList(),
    );
  }

  bool get hasHindiText => legalTextHi.trim().isNotEmpty;
}

/// Development-only repository for IPC Complete Hindi Preview.
/// Gated by `--dart-define=ENABLE_IPC_HINDI_PREVIEW=true`.
class IpcHindiPreviewRepository {
  static const bool isEnabled = bool.fromEnvironment(
    'ENABLE_IPC_HINDI_PREVIEW',
    defaultValue: false,
  );

  static const String assetPath = 'assets/data/ipc_hindi_dev_preview.json';

  static Map<String, IpcHindiPreviewRecord>? _byId;
  static Future<void>? _loading;

  static Future<void> ensureLoaded() async {
    if (!isEnabled || _byId != null) return;
    _loading ??= _load();
    await _loading;
  }

  static Future<void> _load() async {
    final raw = await rootBundle.loadString(assetPath);
    final list = jsonDecode(raw) as List<dynamic>;
    final map = <String, IpcHindiPreviewRecord>{};
    for (final item in list) {
      final rec = IpcHindiPreviewRecord.fromJson(item as Map<String, dynamic>);
      if (rec.sectionId.isNotEmpty) {
        map[rec.sectionId] = rec;
      }
    }
    _byId = map;
  }

  static IpcHindiPreviewRecord? getBySectionId(String sectionId) {
    if (!isEnabled) return null;
    return _byId?[sectionId];
  }

  static IpcHindiPreviewRecord? getBySectionNumber(String sectionNumber) {
    if (!isEnabled) return null;
    return _byId?['IPC_1860_$sectionNumber'];
  }
}

