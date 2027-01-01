import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/tricolour_developer_footer.dart';
import 'user_guide_data.dart';

class UserGuideScreen extends ConsumerStatefulWidget {
  const UserGuideScreen({super.key, this.isAcknowledgements = false});

  final bool isAcknowledgements;

  @override
  ConsumerState<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends ConsumerState<UserGuideScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  final Set<String> _expandedChapters = {'getting_started'};
  final Set<int> _expandedFaqs = {0};

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: MotionKit.dur(context, const Duration(milliseconds: 380)),
      curve: MotionKit.easeOutCubic,
    );
  }

  bool _matchesChapter(GuideChapter chapter, String q) {
    if (q.isEmpty) return true;
    final lower = q.toLowerCase();
    if (chapter.title.en.toLowerCase().contains(lower) ||
        chapter.title.hi.toLowerCase().contains(lower) ||
        chapter.subtitle.en.toLowerCase().contains(lower) ||
        chapter.subtitle.hi.toLowerCase().contains(lower)) {
      return true;
    }
    for (final s in chapter.sections) {
      if (s.title.en.toLowerCase().contains(lower) ||
          s.title.hi.toLowerCase().contains(lower) ||
          s.summary.en.toLowerCase().contains(lower) ||
          s.summary.hi.toLowerCase().contains(lower)) {
        return true;
      }
      for (final step in s.steps) {
        if (step.en.toLowerCase().contains(lower) ||
            step.hi.toLowerCase().contains(lower)) {
          return true;
        }
      }
      for (final ex in s.examples) {
        if (ex.query.en.toLowerCase().contains(lower) ||
            ex.query.hi.toLowerCase().contains(lower) ||
            ex.result.en.toLowerCase().contains(lower) ||
            ex.result.hi.toLowerCase().contains(lower)) {
          return true;
        }
      }
    }
    return false;
  }

  bool _matchesFaq(GuideFaqItem faq, String q) {
    if (q.isEmpty) return true;
    final lower = q.toLowerCase();
    return faq.question.en.toLowerCase().contains(lower) ||
        faq.question.hi.toLowerCase().contains(lower) ||
        faq.answer.en.toLowerCase().contains(lower) ||
        faq.answer.hi.toLowerCase().contains(lower);
  }

  void _navigateToAction(GuideChapter chapter) {
    if (chapter.actionRoute != null) {
      context.push(chapter.actionRoute!);
      return;
    }
    if (chapter.actionBranchIndex != null) {
      final branch = chapter.actionBranchIndex!;
      Navigator.of(context).popUntil((route) => route.isFirst);
      if (branch == 0) context.go('/');
      if (branch == 1) context.go('/notable-changes');
      if (branch == 2) context.go('/situations');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final trimmedQuery = _query.trim();

    final filteredChapters = UserGuideContent.chapters
        .where((c) => _matchesChapter(c, trimmedQuery))
        .toList();
    final filteredFaqs = UserGuideContent.faqs
        .asMap()
        .entries
        .where((e) => _matchesFaq(e.value, trimmedQuery))
        .toList();

    return Scaffold(
      backgroundColor: tokens.bg,
      appBar: AppBar(
        backgroundColor: tokens.navy,
        foregroundColor: Colors.white,
        title: Text(
          widget.isAcknowledgements
              ? 'समर्पण एवं आभार'
              : AppStrings.get(lang, 'howToUseTitle'),
        ),
        centerTitle: false,
        actions: const [
          LanguageSwitcherAction(),
        ],
      ),
      body: widget.isAcknowledgements
          ? SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: tokens.navy,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: tokens.gold.withValues(alpha: 0.55)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.balance_rounded,
                            color: tokens.gold,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'राजस्थान पुलिस के अनुसंधान अधिकारियों हेतु विशेष रूप से विकसित',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: tokens.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'यह मोबाइल एप्लिकेशन राजस्थान पुलिस के अनुसंधान अधिकारियों (Investigating Officers) एवं पुलिसकर्मियों की दैनिक कार्यप्रणाली और आवश्यकताओं को ध्यान में रखते हुए विकसित किया गया है।\n\nइसका उद्देश्य अनुसंधान एवं क्षेत्रीय कार्यों के दौरान संबंधित कानूनी प्रावधानों तक सरल, त्वरित एवं सुविधाजनक पहुँच प्रदान करना है।',
                            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'एप्लिकेशन की प्रमुख विशेषताएँ',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: tokens.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...[
                            'इंटरनेट के बिना कानूनी जानकारी की उपलब्धता।',
                            'स्थानीय डेटाबेस के माध्यम से त्वरित कानूनी खोज।',
                            'घटनाओं के आधार पर संभावित रूप से संबंधित कानूनी धाराओं की खोज।',
                            'पुराने एवं नए आपराधिक कानूनों का तुलनात्मक अध्ययन।',
                            'अनुसंधान प्रक्रिया एवं साक्ष्य संबंधी उपलब्ध कानूनी जानकारी।',
                            'हिंदी, अंग्रेजी एवं हिंग्लिश में खोज की सुविधा।',
                            'सीमित इंटरनेट कनेक्टिविटी वाले क्षेत्रों में उपयोग की सुविधा।',
                            'पुलिसकर्मियों के समय एवं श्रम की बचत।',
                          ].map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded, size: 17, color: tokens.navy),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(item, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'हमारा उद्देश्य',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: tokens.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'राजस्थान पुलिस के अधिकारियों एवं पुलिसकर्मियों के दैनिक कार्यों को तकनीकी सुविधाओं के माध्यम से अधिक सरल, सुलभ एवं प्रभावी बनाने की दिशा में ChittorTech का एक विनम्र प्रयास।\n\nसादर समर्पण एवं सम्मान सहित।\nविकासकर्ता — ChittorTech',
                            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Text(
                      'आवश्यक सूचना: यह ChittorTech द्वारा स्वतंत्र रूप से विकसित कानूनी संदर्भ एवं सहायता एप्लिकेशन है। औपचारिक अनुमति के अभाव में इसे राजस्थान पुलिस का आधिकारिक एप्लिकेशन न माना जाए।',
                      style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted, height: 1.45),
                    ),
                  ),
                ],
              ),
            )
          : CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSpacing.maxContentWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
            // Hero intro banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tokens.navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: tokens.gold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.get(lang, 'howToUseTitle'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.get(lang, 'howToUseHeroBody'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.88),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Searchable help field
            ElevatedSearchField(
              controller: _searchCtrl,
              hintText: AppStrings.get(lang, 'howToUseSearchHint'),
              clearTooltip: AppStrings.get(lang, 'clear'),
              onChanged: (val) => setState(() => _query = val),
              onClear: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
            ),
            const SizedBox(height: 16),

            // Chapters heading
            Text(
              AppStrings.get(lang, 'howToUseChaptersHeading'),
              style: theme.textTheme.titleSmall?.copyWith(
                color: tokens.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),

            if (filteredChapters.isEmpty && filteredFaqs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 42, color: tokens.textMuted),
                    const SizedBox(height: 10),
                    Text(
                      AppStrings.get(lang, 'howToUseNoResults'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

            ...filteredChapters.map((chapter) {
              final isExpanded =
                  trimmedQuery.isNotEmpty || _expandedChapters.contains(chapter.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GuideChapterCard(
                  chapter: chapter,
                  lang: lang,
                  isExpanded: isExpanded,
                  onToggle: () {
                    setState(() {
                      if (_expandedChapters.contains(chapter.id)) {
                        _expandedChapters.remove(chapter.id);
                      } else {
                        _expandedChapters.add(chapter.id);
                      }
                    });
                  },
                  onActionTap: () => _navigateToAction(chapter),
                ),
              );
            }),

            if (filteredFaqs.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                AppStrings.get(lang, 'howToUseFaqHeading'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: tokens.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ...filteredFaqs.map((entry) {
                final idx = entry.key;
                final faq = entry.value;
                final isOpen =
                    trimmedQuery.isNotEmpty || _expandedFaqs.contains(idx);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _FaqCard(
                    faq: faq,
                    lang: lang,
                    isExpanded: isOpen,
                    onToggle: () {
                      setState(() {
                        if (_expandedFaqs.contains(idx)) {
                          _expandedFaqs.remove(idx);
                        } else {
                          _expandedFaqs.add(idx);
                        }
                      });
                    },
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    ),
  ),
),
SliverFillRemaining(
  hasScrollBody: false,
  child: Align(
    alignment: Alignment.bottomCenter,
    child: TricolourDeveloperFooter(
      lang: lang,
      onBackToTop: _scrollToTop,
    ),
  ),
),
],
),
    );
  }
}

class _GuideChapterCard extends StatelessWidget {
  const _GuideChapterCard({
    required this.chapter,
    required this.lang,
    required this.isExpanded,
    required this.onToggle,
    required this.onActionTap,
  });

  final GuideChapter chapter;
  final AppLanguage lang;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isExpanded
              ? chapter.accentColor.withValues(alpha: 0.35)
              : tokens.border,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: chapter.accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(chapter.icon, color: chapter.accentColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapter.title.resolve(lang),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: tokens.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          chapter.subtitle.resolve(lang),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: tokens.textMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    curve: MotionKit.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: MotionKit.easeOutCubic,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(color: tokens.border, height: 1),
                        const SizedBox(height: 12),
                        if (chapter.showWorkflowDiagram) ...[
                          _WorkflowDiagram(lang: lang, accent: chapter.accentColor),
                          const SizedBox(height: 14),
                        ],
                        ...chapter.sections.map(
                          (sec) => _GuideSectionBlock(
                            section: sec,
                            lang: lang,
                            accent: chapter.accentColor,
                          ),
                        ),
                        if (chapter.actionLabel != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: onActionTap,
                              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                              label: Text(chapter.actionLabel!.resolve(lang)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: chapter.accentColor,
                                side: BorderSide(
                                  color: chapter.accentColor.withValues(alpha: 0.45),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _WorkflowDiagram extends StatelessWidget {
  const _WorkflowDiagram({required this.lang, required this.accent});

  final AppLanguage lang;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final steps = UserGuideContent.workflowSteps;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.2)),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: tokens.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: accent.withValues(alpha: 0.3)),
              ),
              child: Text(
                steps[i].resolve(lang),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: tokens.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (i < steps.length - 1)
              Icon(Icons.arrow_forward_ios_rounded, size: 12, color: accent),
          ],
        ],
      ),
    );
  }
}

class _GuideSectionBlock extends StatelessWidget {
  const _GuideSectionBlock({
    required this.section,
    required this.lang,
    required this.accent,
  });

  final GuideSection section;
  final AppLanguage lang;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title.resolve(lang),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: tokens.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            section.summary.resolve(lang),
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          ...section.steps.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${entry.key + 1}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.value.resolve(lang),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.text,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          if (section.examples.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...section.examples.map(
              (ex) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: tokens.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: tokens.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex.query.resolve(lang),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ex.result.resolve(lang),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.text,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (section.note != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: tokens.parchment,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: tokens.gold.withValues(alpha: 0.45)),
              ),
              child: Text(
                section.note!.resolve(lang),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.goldText,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({
    required this.faq,
    required this.lang,
    required this.isExpanded,
    required this.onToggle,
  });

  final GuideFaqItem faq;
  final AppLanguage lang;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.help_outline_rounded, size: 19, color: tokens.navy),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      faq.question.resolve(lang),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: tokens.textMuted),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: MotionKit.easeOutCubic,
            child: isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(color: tokens.border, height: 1),
                        const SizedBox(height: 10),
                        Text(
                          faq.answer.resolve(lang),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: tokens.textMuted,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
