import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/legal_section.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

class SectionDetailScreen extends ConsumerStatefulWidget {
  const SectionDetailScreen({super.key, required this.sectionId});

  final String sectionId;

  @override
  ConsumerState<SectionDetailScreen> createState() => _SectionDetailScreenState();
}

class _SectionDetailScreenState extends ConsumerState<SectionDetailScreen> {
  LegalSection? _section;
  List<SectionCorrespondence> _correspondences = [];
  List<LegalSubsection> _subsections = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final legalRepo = ref.read(legalRepositoryProvider);
    final sec = await legalRepo.getSectionById(widget.sectionId);
    final corrs = sec != null
        ? await legalRepo.getCorrespondencesForSection(sec.id)
        : <SectionCorrespondence>[];
    final subs = sec != null
        ? await legalRepo.getSubsectionsForSection(sec.id)
        : <LegalSubsection>[];

    if (mounted) {
      setState(() {
        _section = sec;
        _correspondences = corrs;
        _subsections = subs;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_section?.localizedCode(lang) ?? ''),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _section == null
              ? EmptyStateView(
                  icon: Icons.error_outline_rounded,
                  title: AppStrings.get(lang, 'noResultsTitle'),
                  subtitle: AppStrings.get(lang, 'noResultsBody'),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        // 1. Heading & Metadata (wraps, never truncated)
                        Text(
                          _section!.localizedTitle(lang),
                          style: theme.textTheme.headlineMedium,
                        ),
                        if (_section!.localizedChapterTitle(lang) != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${_section!.localizedActName(lang)} · ${AppStrings.get(lang, 'chapterLabel')} ${_section!.chapterNumber ?? ''} · ${_section!.localizedChapterTitle(lang)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                        if (_section!.isRepealed ||
                            _section!.englishVerificationStatus == 'source_unavailable' ||
                            _section!.effectiveDate != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              if (_section!.isRepealed)
                                _MetaChip(
                                  label:
                                      '${AppStrings.get(lang, 'repealedLabel')} (${_section!.effectiveTo ?? AppStrings.get(lang, 'historicalLabel')})',
                                  bg: tokens.dangerBg,
                                  fg: tokens.danger,
                                ),
                              if (_section!.englishVerificationStatus == 'source_unavailable')
                                _MetaChip(
                                  label: AppStrings.get(lang, 'sourceTextUnavailable'),
                                  bg: const Color(0xFFE6E9F1),
                                  fg: tokens.text,
                                ),
                              if (_section!.effectiveDate != null)
                                _MetaChip(
                                  label:
                                      '${AppStrings.get(lang, 'effectiveDate')}: ${DateFormatter.formatDisplayDate(_section!.effectiveDate)}',
                                  bg: const Color(0xFFE6E9F1),
                                  fg: tokens.text,
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),

                        // 1. Field Summary
                        if (_section!.localizedExplanation(lang) != null) ...[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.get(lang, 'shortExplanation'),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: tokens.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _section!.localizedExplanation(lang)!,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],

                        // 2. Statutory Text (serif, 4px navy bar, never shortened)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                AppStrings.get(lang, 'legalText'),
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            IconButton(
                              key: const Key('copy_statutory_text_button'),
                              icon: const Icon(Icons.copy_rounded, size: 20),
                              tooltip: lang == AppLanguage.hi ? 'कॉपी करें' : 'Copy',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _copyStatutoryText(
                                context,
                                _section!,
                                _correspondences,
                                lang,
                              ),
                            ),
                            IconButton(
                              key: const Key('share_statutory_text_button'),
                              icon: const Icon(Icons.share_rounded, size: 20),
                              tooltip: lang == AppLanguage.hi ? 'शेयर करें' : 'Share',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _shareStatutoryText(
                                _section!,
                                _correspondences,
                                lang,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (lang == AppLanguage.hi &&
                            (_section!.hindiVerificationStatus == 'source_unavailable' ||
                                _section!.legalTextHi == null ||
                                _section!.legalTextHi!.trim().isEmpty)) ...[
                          NoticeBanner(
                            tone: NoticeTone.green,
                            message: AppStrings.get(lang, 'hindiTextUnavailableNotice'),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                        Container(
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            border: Border.all(color: tokens.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(left: BorderSide(color: tokens.navy, width: 4)),
                            ),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SelectableText(
                                  _section!.localizedText(lang),
                                  style: theme.textTheme.bodyLarge,
                                ),
                                if (_subsections.isNotEmpty &&
                                    (lang == AppLanguage.en ||
                                        _section!.legalTextHi == null ||
                                        _section!.legalTextHi!.trim().isEmpty)) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    AppStrings.subsectionsTitle(lang, _subsections.length),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: tokens.navy,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  ..._subsections.map((sub) => Padding(
                                        padding: const EdgeInsets.only(bottom: 6),
                                        child: Text(
                                          '${sub.subsectionLabel} ${sub.subsectionTextEn}',
                                          style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
                                        ),
                                      )),
                                ],
                              ],
                            ),
                          ),
                        ),

                        // 3. Dynamic Act Mapping (IPC–BNS / CrPC–BNSS / IEA–BSA)
                        if (_correspondences.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            _mappingTitleForAct(_section!.actCode, lang),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ..._correspondences.map((corr) {
                            final isSource = corr.sourceSectionId == _section!.id;
                            final counterpart =
                                isSource ? corr.targetSection : corr.sourceSection;
                            final cpIsBns = counterpart?.actCode == 'BNS_2023';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      MappingBadge(type: corr.mappingType, lang: lang),
                                      if (counterpart != null) ...[
                                        const SizedBox(height: AppSpacing.sm),
                                        InkWell(
                                          onTap: () =>
                                              context.push('/section/${counterpart.id}'),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              IdTag(
                                                label: counterpart.localizedCode(lang),
                                                color: cpIsBns ? tokens.bns : tokens.ipc,
                                                bg: cpIsBns ? tokens.bnsBg : tokens.ipcBg,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  counterpart.localizedTitle(lang),
                                                  style: theme.textTheme.titleMedium?.copyWith(
                                                    color: tokens.navy,
                                                  ),
                                                ),
                                              ),
                                              Icon(
                                                Icons.open_in_new_rounded,
                                                size: 18,
                                                color: tokens.textMuted,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        corr.localizedExplanation(lang),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      SizedBox(
                                        width: double.infinity,
                                        child: FilledButton(
                                          onPressed: () => context.push(
                                            '/comparison/${corr.id}',
                                            extra: corr,
                                          ),
                                          child: Text(AppStrings.get(lang, 'compareBtn')),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],

                        // 4. Separately Labelled Classification Card
                        if (_section!.punishmentSummary != null ||
                            _section!.cognizable != null ||
                            _section!.amendmentAct != null ||
                            _section!.verificationNotes != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            AppStrings.get(lang, 'classificationLabel'),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_section!.punishmentSummary != null)
                                    _LabeledRow(
                                      label: AppStrings.get(lang, 'punishmentBnssLabel'),
                                      value: _section!.localizedPunishment(lang) ??
                                          _section!.punishmentSummary!,
                                    ),
                                  if (_section!.cognizable != null || _section!.bailable != null)
                                    _LabeledRow(
                                      label: AppStrings.get(lang, 'classificationLabel'),
                                      value:
                                          '${_section!.localizedCognizable(lang) ?? '-'} · ${_section!.localizedBailable(lang) ?? '-'} · ${_section!.localizedTriableBy(lang) ?? '-'}',
                                    ),
                                  if (_section!.amendmentAct != null)
                                    _LabeledRow(
                                      label: AppStrings.get(lang, 'amendmentHistoryLabel'),
                                      value: _section!.amendmentAct!,
                                    ),
                                  if (_section!.verificationNotes != null)
                                    _LabeledRow(
                                      label: AppStrings.get(lang, 'noteLabel'),
                                      value: _section!.verificationNotes!,
                                      isLast: true,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: AppSpacing.md),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.get(lang, 'officialSource'),
                                  style: theme.textTheme.labelLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(_section!.sourceUrl, style: theme.textTheme.bodySmall),
                                if (_section!.lastVerifiedAt != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${AppStrings.get(lang, 'lastVerified')}: ${DateFormatter.formatDisplayDate(_section!.lastVerifiedAt)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusId),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}

Future<void> _copyStatutoryText(
  BuildContext context,
  LegalSection section,
  List<SectionCorrespondence> correspondences,
  AppLanguage lang,
) async {
  final text = _buildShareableProvisionText(section, correspondences, lang);
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        lang == AppLanguage.hi
            ? 'कानूनी पाठ क्लिपबोर्ड पर कॉपी हो गया।'
            : 'Statutory text copied to clipboard.',
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}

Future<void> _shareStatutoryText(
  LegalSection section,
  List<SectionCorrespondence> correspondences,
  AppLanguage lang,
) async {
  final text = _buildShareableProvisionText(section, correspondences, lang);
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      subject: '${section.actCode} Section ${section.sectionNumber}',
    ),
  );
}

String _buildShareableProvisionText(
  LegalSection section,
  List<SectionCorrespondence> correspondences,
  AppLanguage lang,
) {
  final actName = section.localizedActName(lang);
  final title = section.localizedTitle(lang).trim();
  final legalText = section.localizedText(lang).trim();
  final sectionHeading = lang == AppLanguage.hi
      ? 'धारा ${section.sectionNumber}${title.isNotEmpty ? ' — $title' : ''}'
      : 'Section ${section.sectionNumber}${title.isNotEmpty ? ' — $title' : ''}';

  final buffer = StringBuffer()
    ..writeln(lang == AppLanguage.hi ? 'साझा किया गया कानूनी प्रावधान' : 'Shared Legal Provision')
    ..writeln(actName)
    ..writeln()
    ..writeln(sectionHeading)
    ..writeln()
    ..writeln(legalText);

  if (correspondences.isNotEmpty) {
    buffer.writeln();
    buffer.writeln(_mappingTitleForAct(section.actCode, lang));
    for (final c in correspondences) {
      final target = c.targetSection ?? c.sourceSection;
      if (target != null) {
        buffer.writeln(
          '• ${target.localizedCode(lang)}: ${target.localizedTitle(lang)}',
        );
      }
    }
  }

  final classificationParts = <String>[];
  final cog = section.localizedCognizable(lang);
  final bail = section.localizedBailable(lang);
  final pun = section.localizedPunishment(lang);
  if (cog != null && cog.trim().isNotEmpty) {
    classificationParts.add(cog.trim());
  }
  if (bail != null && bail.trim().isNotEmpty) {
    classificationParts.add(bail.trim());
  }
  if (pun != null && pun.trim().isNotEmpty) {
    classificationParts.add(pun.trim());
  }
  if (classificationParts.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln(
        '${lang == AppLanguage.hi ? 'वर्गीकरण' : 'Classification'}: ${classificationParts.join(' | ')}',
      );
  }

  final sourceText = section.sourceUrl.trim().isNotEmpty
      ? section.sourceUrl.trim()
      : (lang == AppLanguage.hi ? 'आधिकारिक वैधानिक संदर्भ' : 'Official statutory reference');
  buffer
    ..writeln()
    ..writeln('${lang == AppLanguage.hi ? 'स्रोत' : 'Source'}: $sourceText')
    ..writeln()
    ..write(
      lang == AppLanguage.hi
          ? '${AppStrings.get(lang, 'appTitle')} के माध्यम से साझा किया गया'
          : 'Shared via ${AppStrings.get(lang, 'appTitle')}',
    );

  return buffer.toString();
}

String _mappingTitleForAct(String actCode, AppLanguage lang) {
  if (lang == AppLanguage.hi) {
    if (actCode == 'CRPC_1973' || actCode == 'BNSS_2023') {
      return 'CrPC–BNSS मिलान';
    }
    if (actCode == 'IEA_1872' || actCode == 'BSA_2023') {
      return 'IEA–BSA मिलान';
    }
    return 'IPC–BNS मिलान';
  }
  switch (actCode) {
    case 'CRPC_1973':
    case 'BNSS_2023':
      return 'CrPC–BNSS Mapping';
    case 'IEA_1872':
    case 'BSA_2023':
      return 'IEA–BSA Mapping';
    default:
      return 'IPC–BNS Mapping';
  }
}

class _LabeledRow extends StatelessWidget {
  const _LabeledRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
