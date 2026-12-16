import 'package:flutter/material.dart';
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
  });

  final SectionWithMappings item;
  final AppLanguage lang;
  final VoidCallback onTap;
  final VoidCallback? onCompare;
  final bool expandable;
  final bool reversePair;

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
      final isBns = s.actCode == 'BNS_2023';
      return (
        s.localizedCode(widget.lang),
        isBns ? tokens.bns : tokens.ipc,
        isBns ? tokens.bnsBg : tokens.ipcBg,
      );
    }

    final firstTag = tagFor(sec);
    final secondTag = counterpart != null ? tagFor(counterpart) : null;
    final pair = widget.reversePair && secondTag != null
        ? [secondTag, firstTag]
        : [firstTag, ?secondTag];

    final explanation = sec.localizedExplanation(widget.lang) ??
        primaryCorr?.localizedExplanation(widget.lang) ??
        sec.localizedText(widget.lang);

    return Semantics(
      button: true,
      toggled: widget.expandable ? _expanded : null,
      label: '${sec.localizedCode(widget.lang)}${counterpart != null ? " → ${counterpart.localizedCode(widget.lang)}" : ""}, ${sec.localizedTitle(widget.lang)}',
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
                      IdTag(label: pair[1].$1, color: pair[1].$2, bg: pair[1].$3),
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
                if (sec.verificationStatus != VerificationStatus.verified ||
                    (primaryCorr != null && primaryCorr.reviewStatus != VerificationStatus.verified)) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.rate_review_outlined, size: 15, color: tokens.danger),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          AppStrings.get(widget.lang, 'needsReviewBadge'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: tokens.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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
