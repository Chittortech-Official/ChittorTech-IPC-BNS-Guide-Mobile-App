import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/legal_domain.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/providers/app_providers.dart';
import 'motion_kit.dart';

/// Compact act+section identification pill (`IPC 302` blue / `BNS 103(1)` green).
class IdTag extends StatelessWidget {
  const IdTag({
    super.key,
    required this.label,
    required this.color,
    required this.bg,
    this.fontSize = 13.5,
  });

  final String label;
  final Color color;
  final Color bg;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusId),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

enum NoticeTone { gold, green, red }

/// Left 4px-ruled legal/caution notice matching Claude's `DESIGN_SYSTEM.md`.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.message,
    this.tone = NoticeTone.gold,
    this.icon,
    this.title,
    this.onTap,
    this.trailing,
  });

  final String message;
  final NoticeTone tone;
  final IconData? icon;
  final String? title;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final (border, bg, fg) = switch (tone) {
      NoticeTone.gold => (tokens.gold, const Color(0xFFFBF5E6), tokens.text),
      NoticeTone.green => (tokens.bns, const Color(0xFFEAF5EF), tokens.text),
      NoticeTone.red => (tokens.danger, tokens.dangerBg, const Color(0xFF6F1812)),
    };

    final content = ClipRRect(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(AppSpacing.radiusSm),
        bottomRight: Radius.circular(AppSpacing.radiusSm),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          border: Border(left: BorderSide(color: border, width: 4)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
        crossAxisAlignment: title != null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: tone == NoticeTone.gold ? tokens.caution : border),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 6),
            trailing!,
          ],
        ],
      ),
      ),
    );

    if (onTap == null) return content;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(AppSpacing.radiusSm),
          bottomRight: Radius.circular(AppSpacing.radiusSm),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          child: content,
        ),
      ),
    );
  }
}

/// 48dp+ search field with 1.5px border and Navy2 focus ring.
class ElevatedSearchField extends StatefulWidget {
  const ElevatedSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.clearTooltip,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onTap,
    this.onVoicePressed,
    this.isListening = false,
    this.voiceTooltip = 'Voice search',
    this.readOnly = false,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hintText;
  final String clearTooltip;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onTap;
  final VoidCallback? onVoicePressed;
  final bool isListening;
  final String voiceTooltip;
  final bool readOnly;
  final bool autofocus;

  @override
  State<ElevatedSearchField> createState() => _ElevatedSearchFieldState();
}

class _ElevatedSearchFieldState extends State<ElevatedSearchField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() => _focused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: MotionKit.dur(context, const Duration(milliseconds: 200)),
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(
          color: _focused ? tokens.navy2 : tokens.border,
          width: _focused ? 2.0 : 1.5,
        ),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        onTap: widget.onTap,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.search,
        style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(color: tokens.textMuted),
          prefixIcon: Icon(Icons.search_rounded, color: tokens.textMuted, size: 22),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.controller.text.isNotEmpty && !widget.readOnly)
                IconButton(
                  tooltip: widget.clearTooltip,
                  onPressed: widget.onClear,
                  icon: Icon(Icons.close_rounded, size: 20, color: tokens.textMuted),
                ),
              if (widget.onVoicePressed != null && !widget.readOnly)
                IconButton(
                  tooltip: widget.voiceTooltip,
                  onPressed: widget.onVoicePressed,
                  icon: Icon(
                    widget.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                    size: 22,
                    color: widget.isListening ? const Color(0xFFDC2626) : tokens.navy,
                  ),
                ),
            ],
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

class FilterOption<T> {
  const FilterOption({
    required this.value,
    required this.label,
    this.accent,
  });

  final T value;
  final String label;
  final Color? accent;
}

/// Segmented control matching Claude's `#E6E9F1` track + white active pill.
class SegmentedControlBar<T> extends StatelessWidget {
  const SegmentedControlBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<FilterOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE6E9F1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.value == selected;
          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              label: opt.label,
              child: InkWell(
                onTap: () => onSelected(opt.value),
                borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
                child: AnimatedContainer(
                  duration: MotionKit.dur(context, const Duration(milliseconds: 120)),
                  constraints: const BoxConstraints(minHeight: 42),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? tokens.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
                    boxShadow: isSelected
                        ? const [BoxShadow(color: Color(0x18000000), blurRadius: 2, offset: Offset(0, 1))]
                        : const [],
                  ),
                  child: Center(
                    child: Text(
                      opt.label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isSelected ? tokens.navy : tokens.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Horizontally scrollable 48dp filter chip bar (used in Changes & Filter Sheet).
class SingleRowFilterBar<T> extends StatelessWidget {
  const SingleRowFilterBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<FilterOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(options.length, (i) {
          final opt = options[i];
          final isSelected = opt.value == selected;
          return Padding(
            padding: EdgeInsets.only(right: i < options.length - 1 ? AppSpacing.xs : 0),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: opt.label,
              child: InkWell(
                onTap: () => onSelected(opt.value),
                borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
                child: AnimatedContainer(
                  duration: MotionKit.dur(context, const Duration(milliseconds: 120)),
                  constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? tokens.navy : tokens.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
                    border: Border.all(
                      color: isSelected ? tokens.navy : tokens.border,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      opt.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isSelected ? Colors.white : tokens.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Visual directional divider (`IPC 1860 -> BNS 2023`) in Comparison Screen.
class ComparisonConnector extends StatelessWidget {
  const ComparisonConnector({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Divider(color: tokens.border)),
          Flexible(
            flex: 6,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: tokens.bg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: tokens.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_downward_rounded, size: 15, color: tokens.textMuted),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: tokens.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: Divider(color: tokens.border)),
        ],
      ),
    );
  }
}

/// Branded AppBar title with ChittorTech logo + two-line wordmark.
class BnsHeaderTitle extends StatelessWidget {
  const BnsHeaderTitle({
    super.key,
    required this.logoAsset,
    required this.subtitle,
  });

  final String logoAsset;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            logoAsset,
            width: 34,
            height: 34,
            fit: BoxFit.contain,
            semanticLabel: 'ChittorTech',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Chittor',
                      style: TextStyle(color: Colors.white),
                    ),
                    TextSpan(
                      text: 'Tech',
                      style: TextStyle(color: tokens.gold),
                    ),
                  ],
                ),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  color: Colors.white.withValues(alpha: 0.82),
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Global compact 3-domain selector (`Offences | Procedure | Evidence`)
/// that persists selection via [lawDomainProvider] and updates all 3 tabs.
class LegalDomainSelector extends ConsumerWidget {
  const LegalDomainSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domain = ref.watch(lawDomainProvider);
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final dur = MotionKit.dur(context, const Duration(milliseconds: 220));

    final visibleDomains = (lang == AppLanguage.hi && !AppConstants.useStagingDataset)
        ? const [LegalDomain.offences]
        : LegalDomain.values;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: visibleDomains.map((item) {
          final selected = item == domain;
          return Expanded(
            child: Semantics(
              button: true,
              selected: selected,
              label: '${item.shortLabel(lang)} (${item.pairLabel})',
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                onTap: () {
                  if (!selected) {
                    setLawDomain(ref, item);
                  }
                },
                child: AnimatedContainer(
                  duration: dur,
                  curve: MotionKit.easeOutCubic,
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                  decoration: BoxDecoration(
                    color: selected ? tokens.navy : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.shortLabel(lang),
                          maxLines: 1,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : tokens.text,
                          ),
                        ),
                        Text(
                          item.pairLabel,
                          maxLines: 1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: selected ? const Color(0xFFDDE6FF) : tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
