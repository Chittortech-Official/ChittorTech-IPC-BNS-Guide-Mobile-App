import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/saved_sections_repository.dart';

void openSectionInConverter(
  BuildContext context,
  WidgetRef ref, {
  required String actCode,
  required String sectionNumber,
}) {
  ref.read(converterPrefillProvider.notifier).state = (
    actCode: actCode,
    sectionNumber: sectionNumber,
  );
  context.go('/converter');
}

Future<void> toggleSaveSection(
  WidgetRef ref, {
  required String sectionId,
  required String actCode,
  required String sectionNumber,
}) async {
  final savedState = ref.read(savedSectionsProvider);
  final notifier = ref.read(savedSectionsProvider.notifier);
  if (savedState.isSaved(sectionId)) {
    await notifier.removeBookmark(sectionId: sectionId);
  } else {
    await notifier.addBookmark(
      sectionId: sectionId,
      actCode: actCode,
      sectionNumber: sectionNumber,
      collectionId: 'all',
    );
  }
}

class SaveSectionButton extends ConsumerWidget {
  const SaveSectionButton({
    super.key,
    required this.sectionId,
    required this.actCode,
    required this.sectionNumber,
    this.pinLabel = false,
  });

  final String sectionId;
  final String actCode;
  final String sectionNumber;
  final bool pinLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final isHi = lang == AppLanguage.hi;
    final isSaved = ref.watch(savedSectionsProvider).isSaved(sectionId);
    final tokens = context.tokens;

    final label = isSaved
        ? (isHi ? 'सहेजी गई' : 'Saved')
        : pinLabel
            ? (isHi ? 'सहेजी गई धाराओं में जोड़ें' : 'Pin to Saved')
            : (isHi ? 'धारा सहेजें' : 'Save Section');

    return TextButton.icon(
      icon: Icon(
        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        size: 18,
        color: isSaved ? tokens.gold : tokens.navy,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: isSaved ? tokens.gold : tokens.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: () => toggleSaveSection(
        ref,
        sectionId: sectionId,
        actCode: actCode,
        sectionNumber: sectionNumber,
      ),
    );
  }
}

class SectionQuickActions extends ConsumerWidget {
  const SectionQuickActions({
    super.key,
    required this.sectionId,
    required this.actCode,
    required this.sectionNumber,
  });

  final String sectionId;
  final String actCode;
  final String sectionNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final isHi = lang == AppLanguage.hi;
    final isSaved = ref.watch(savedSectionsProvider).isSaved(sectionId);
    final tokens = context.tokens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(
            isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            size: 20,
            color: isSaved ? tokens.gold : tokens.textMuted,
          ),
          tooltip: isSaved
              ? (isHi ? 'सहेजी गई' : 'Saved')
              : (isHi ? 'धारा सहेजें' : 'Save Section'),
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          padding: const EdgeInsets.all(6),
          onPressed: () => toggleSaveSection(
            ref,
            sectionId: sectionId,
            actCode: actCode,
            sectionNumber: sectionNumber,
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.swap_horiz_rounded,
            size: 20,
            color: tokens.navy,
          ),
          tooltip: isHi ? 'परिवर्तक में खोलें' : 'Open in Converter',
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          padding: const EdgeInsets.all(6),
          onPressed: () => openSectionInConverter(
            context,
            ref,
            actCode: actCode,
            sectionNumber: sectionNumber,
          ),
        ),
      ],
    );
  }
}
