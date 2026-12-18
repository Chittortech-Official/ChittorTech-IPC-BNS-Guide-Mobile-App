import 'package:flutter/material.dart';
import '../../core/constants/legal_domain.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/models/legal_section.dart';
import '../../data/repositories/legal_repository.dart';
import 'motion_kit.dart';
import 'premium_ui_components.dart';
import 'status_badges.dart';

/// Displays a legal section with its IPC <-> BNS counterpart, mapping badge,
/// and optional expandable details ("Open section" + "Compare") matching Claude's ResultCard.
class SectionMappingCard extends StatefulWidget {
  const SectionMappingCard({
    super.key,
    required this.item,
    required this.lang,
    required this.onTap,
    this.onCompare,
    this.expandable = true,
    this.reversePair = false,
    this.followDirection = false,
  });

  final SectionWithMappings item;
  final AppLanguage lang;
  final VoidCallback onTap;
  final VoidCallback? onCompare;
  final bool expandable;
  final bool reversePair;
  final bool followDirection;

  @override
  State<SectionMappingCard> createState() => _SectionMappingCardState();
}

class _SectionMappingCardState extends State<SectionMappingCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final sec = widget.item.section;
    final primaryCorr = widget.item.primaryCorrespondence;

    LegalSection? counterpart;
    if (primaryCorr != null) {
      counterpart = primaryCorr.sourceSectionId == sec.id
          ? primaryCorr.targetSection
          : primaryCorr.sourceSection;
    }

    (String, Color, Color) tagFor(LegalSection s) {
      final isNew = LegalDomain.isNewActCode(s.actCode);
      return (
        s.localizedCode(widget.lang),
        isNew ? tokens.bns : tokens.ipc,
        isNew ? tokens.bnsBg : tokens.ipcBg,
      );
    }

    final secIsNew = LegalDomain.isNewActCode(sec.actCode);
    final cpIsNew = counterpart != null && LegalDomain.isNewActCode(counterpart.actCode);
    final firstTag = tagFor(sec);
    final secondTag = counterpart != null ? tagFor(counterpart) : null;

    // Collect distinct counterparts for 1:N / N:1 awareness when followDirection is enabled.
    final counterparts = <LegalSection>[];
    final seenCpIds = <String>{};
    for (final c in widget.item.correspondences) {
      final cp = c.sourceSectionId == sec.id ? c.targetSection : c.sourceSection;
      if (cp != null && seenCpIds.add(cp.id)) {
        counterparts.add(cp);
      }
    }

    final List<(String, Color, Color)> pair;
    final String semanticCodes;
    int extraCounterparts = 0;

    if (widget.followDirection) {
      // Converter directional ordering: Source Act (left) -> Destination Act (right).
      if (counterparts.isNotEmpty) {
        final primaryTarget = counterparts.first;
        final targetTags = counterparts.take(2).map(tagFor).toList();
        extraCounterparts = counterparts.length > 2 ? counterparts.length - 2 : 0;
        pair = [firstTag, ...targetTags];
        semanticCodes =
            '${sec.localizedCode(widget.lang)} → ${primaryTarget.localizedCode(widget.lang)}';
      } else {
        pair = [
          firstTag,
          (
            AppStrings.get(widget.lang, 'noCounterpart'),
            tokens.textMuted,
            tokens.bg,
          ),
        ];
        semanticCodes = sec.localizedCode(widget.lang);
      }
    } else if (secondTag == null) {
      pair = [firstTag];
      semanticCodes = sec.localizedCode(widget.lang);
    } else if (!secIsNew && cpIsNew) {
      // Universal new-law-first presentation rule outside directional Converter cards.
      pair = [secondTag, firstTag];
      semanticCodes =
          '${counterpart.localizedCode(widget.lang)} → ${sec.localizedCode(widget.lang)}';
    } else {
      pair = [firstTag, secondTag];
      semanticCodes =
          '${sec.localizedCode(widget.lang)} → ${counterpart!.localizedCode(widget.lang)}';
    }

    final explanation = sec.localizedExplanation(widget.lang) ??
        primaryCorr?.localizedExplanation(widget.lang) ??
        sec.localizedText(widget.lang);

    return Semantics(
      button: true,
      toggled: widget.expandable ? _expanded : null,
      label: '$semanticCodes, ${sec.localizedTitle(widget.lang)}',
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: widget.expandable
              ? () => setState(() => _expanded = !_expanded)
              : widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IdTag(label: pair[0].$1, color: pair[0].$2, bg: pair[0].$3),
                    if (pair.length > 1) ...[
                      Icon(Icons.chevron_right_rounded, size: 18, color: tokens.textMuted),
                      for (var i = 1; i < pair.length; i++)
                        IdTag(label: pair[i].$1, color: pair[i].$2, bg: pair[i].$3),
                      if (extraCounterparts > 0)
                        IdTag(
                          label: '+$extraCounterparts',
                          color: tokens.textMuted,
                          bg: tokens.bg,
                        ),
                    ],
                    if (primaryCorr != null)
                      MappingBadge(type: primaryCorr.mappingType, lang: widget.lang),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  sec.localizedTitle(widget.lang),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: tokens.text,
                  ),
                ),
                if (widget.expandable)
                  AnimatedSize(
                    duration: MotionKit.dur(
                      context,
                      _expanded ? MotionKit.cardExpandDuration : MotionKit.cardCollapseDuration,
                    ),
                    curve: _expanded ? MotionKit.easeOutQuad : MotionKit.easeInOutQuad,
                    alignment: Alignment.topCenter,
                    child: _expanded
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.sm),
                              const Divider(),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                explanation,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  PressScale(
                                    child: FilledButton(
                                      onPressed: widget.onTap,
                                      child: Text(AppStrings.get(widget.lang, 'openSection')),
                                    ),
                                  ),
                                  if (widget.onCompare != null && primaryCorr != null)
                                    PressScale(
                                      child: OutlinedButton(
                                        onPressed: widget.onCompare,
                                        child: Text(AppStrings.get(widget.lang, 'compareBtn')),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          )
                        : const SizedBox(width: double.infinity),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
