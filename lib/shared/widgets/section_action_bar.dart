import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/providers/app_providers.dart';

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

/// Removed Saved Section button — renders nothing while preserving call-site compatibility.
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
    return const SizedBox.shrink();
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
    final tokens = context.tokens;

    return IconButton(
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
    );
  }
}
