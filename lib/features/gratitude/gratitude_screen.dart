import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/tricolour_developer_footer.dart';
import 'gratitude_data.dart';

/// Native offline Gratitude & Acknowledgements screen sourced faithfully from
/// `site/app/acknowledgements/acknowledgements-client.jsx`.
class GratitudeScreen extends ConsumerStatefulWidget {
  const GratitudeScreen({super.key});

  @override
  ConsumerState<GratitudeScreen> createState() => _GratitudeScreenState();
}

class _GratitudeScreenState extends ConsumerState<GratitudeScreen> {
  final ScrollController _scrollController = ScrollController();
  final Set<String> _expandedOfficers = {
    gratitudeSeniorOfficers.first.id,
  };

  @override
  void dispose() {
    _scrollController.dispose();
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

  void _toggleOfficer(String id) {
    setState(() {
      if (_expandedOfficers.contains(id)) {
        _expandedOfficers.remove(id);
      } else {
        _expandedOfficers.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final isHi = lang == AppLanguage.hi;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isHi ? 'आभार' : 'Gratitude',
          style: theme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: const [
          LanguageSwitcherAction(),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1 & 2. Hero: Acknowledging Chittorgarh Police + Vijay Stambh
                      StaggeredEntrance(
                        index: 0,
                        child: _HeroSectionCard(isHi: isHi),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 3. Senior Leadership Heading
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHi
                                  ? 'गहन सम्मान एवं कृतज्ञता के साथ'
                                  : 'WITH DEEPEST RESPECT AND GRATITUDE',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: tokens.terracotta,
                                letterSpacing: isHi ? 0 : 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: isHi
                                        ? 'प्रेरणादायी नेतृत्व। '
                                        : 'Leadership that inspires. ',
                                    style: theme.textTheme.headlineLarge
                                        ?.copyWith(color: tokens.navy),
                                  ),
                                  TextSpan(
                                    text: isHi
                                        ? 'जनसेवा को समर्पित नवाचार।'
                                        : 'Innovation that serves.',
                                    style: theme.textTheme.headlineLarge
                                        ?.copyWith(
                                      color: tokens.terracotta,
                                      fontStyle: isHi
                                          ? FontStyle.normal
                                          : FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // 4, 5, 6. Officer Sections
                      ...List.generate(gratitudeSeniorOfficers.length, (i) {
                        final officer = gratitudeSeniorOfficers[i];
                        final expanded = _expandedOfficers.contains(officer.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: StaggeredEntrance(
                            index: i + 1,
                            child: _OfficerCard(
                              officer: officer,
                              lang: lang,
                              expanded: expanded,
                              onToggle: () => _toggleOfficer(officer.id),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: AppSpacing.xs),

                      // 7 & 8. Shared Journey of Digital Innovation + Digital Jan Sunwai Portal
                      StaggeredEntrance(
                        index: 4,
                        child: _JourneySectionCard(isHi: isHi),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // 9. Our Gratitude Extends to Every Rank
                      StaggeredEntrance(
                        index: 5,
                        child: _RanksSectionCard(isHi: isHi),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // 10, 11, 12, 13. Closing Commitment, Team ChittorTech & Disclaimer
                      StaggeredEntrance(
                        index: 6,
                        child: _ClosingAndDisclaimerCard(isHi: isHi),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 14. Existing native Tricolour Footer
            const SizedBox(height: AppSpacing.xs),
            TricolourDeveloperFooter(
              lang: lang,
              onBackToTop: _scrollToTop,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSectionCard extends StatelessWidget {
  const _HeroSectionCard({required this.isHi});

  final bool isHi;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: tokens.gold, width: 3)),
        ),
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Neutral native acknowledgement emblem (no official police insignia).
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: tokens.parchment,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tokens.borderStrong),
                  ),
                  child: Icon(
                    Icons.workspace_premium_outlined,
                    size: 26,
                    color: tokens.terracotta,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isHi
                        ? 'चित्तौड़टेक की ओर से सादर आभार'
                        : 'WITH SINCERE GRATITUDE FROM CHITTORTECH',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: tokens.terracotta,
                      letterSpacing: isHi ? 0 : 0.7,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isHi
                  ? 'चित्तौड़गढ़ पुलिस के प्रति सादर आभार'
                  : 'Acknowledging Chittorgarh Police',
              style: theme.textTheme.displayLarge?.copyWith(
                fontSize: isHi ? 24 : 26,
                color: tokens.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isHi
                  ? 'सम्मान, सराहना और कृतज्ञता के साथ।'
                  : 'With respect, appreciation, and gratitude.',
              style: theme.textTheme.titleLarge?.copyWith(
                color: tokens.terracotta,
                fontStyle: isHi ? FontStyle.normal : FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isHi
                  ? 'न्याय सेतु के विकास के दौरान चित्तौड़गढ़ पुलिस के नेतृत्व, अधिकारियों और समस्त कर्मियों के प्रति उनके बहुमूल्य समय, व्यावहारिक सुझावों और मार्गदर्शन के लिए चित्तौड़टेक सादर आभार व्यक्त करता है।'
                  : 'ChittorTech extends its sincere gratitude to the leadership, officers, and personnel of Chittorgarh Police for their valuable time, practical insights, and guidance during the development of Nyaya Setu.',
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
            ),
            const SizedBox(height: 8),
            Text(
              isHi
                  ? 'उनके दृष्टिकोण ने हमें सरल एवं सुलभ विधिक जानकारी के व्यावहारिक महत्व तथा विधिक जागरूकता को सुदृढ़ करने में तकनीक की भूमिका को बेहतर ढंग से समझने में सहायता की है।'
                  : 'Their perspectives have helped us better understand the practical importance of accessible legal information and the role technology can play in strengthening legal awareness.',
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: Container(
                width: double.infinity,
                color: tokens.bg,
                child: AspectRatio(
                  aspectRatio: 960 / 505,
                  child: Image.asset(
                    AppConstants.fortIllustrationAsset,
                    fit: BoxFit.contain,
                    cacheWidth: 960,
                    semanticLabel: isHi
                        ? 'चित्तौड़गढ़ दुर्ग एवं विजय स्तंभ का ऐतिहासिक कलात्मक चित्रण'
                        : 'Chittorgarh Fort and Vijay Stambh heritage illustration',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfficerCard extends StatelessWidget {
  const _OfficerCard({
    required this.officer,
    required this.lang,
    required this.expanded,
    required this.onToggle,
  });

  final GratitudeOfficerEntry officer;
  final AppLanguage lang;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final isHi = lang == AppLanguage.hi;
    final paras = officer.paragraphs(lang);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Neutral native officer recognition badge (no police insignia).
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tokens.navyBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: tokens.navy.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Icon(
                    Icons.account_balance_outlined,
                    size: 22,
                    color: tokens.navy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        officer.name(lang),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: tokens.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        officer.role(lang),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: tokens.forest,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        officer.tagline(lang),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.terracotta,
                          fontWeight: FontWeight.w600,
                          fontStyle:
                              isHi ? FontStyle.normal : FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: tokens.gold.withValues(alpha: 0.35), height: 1),
            const SizedBox(height: 10),
            Text(
              paras.first,
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
            ),
            AnimatedSize(
              duration: MotionKit.dur(
                context,
                expanded
                    ? MotionKit.cardExpandDuration
                    : MotionKit.cardCollapseDuration,
              ),
              curve:
                  expanded ? MotionKit.easeOutQuad : MotionKit.easeInOutQuad,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: paras
                          .skip(1)
                          .map(
                            (p) => Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                p,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: tokens.text,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: Key('officer_toggle_${officer.id}'),
                onPressed: onToggle,
                icon: Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                ),
                label: Text(
                  expanded
                      ? (isHi ? 'कम दिखाएँ' : 'Show less')
                      : (isHi ? 'पूरा आभार संदेश पढ़ें' : 'Read full appreciation'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JourneySectionCard extends StatelessWidget {
  const _JourneySectionCard({required this.isHi});

  final bool isHi;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final paras = isHi
        ? const [
            'चित्तौड़गढ़ के लिए सार्थक तकनीकी समाधान विकसित करने की हमारी यात्रा न्याय सेतु से भी पहले प्रारम्भ हुई थी।',
            'डिजिटल जनसुनवाई पोर्टल की पहल पर पूर्व में कार्य करते हुए चित्तौड़टेक को तकनीक के माध्यम से जनसुनवाई एवं शिकायत निवारण प्रक्रिया को अधिक सुलभ बनाने की दिशा में योगदान देने का अवसर प्राप्त हुआ।',
            'इस अनुभव ने नागरिक-केंद्रित डिजिटल सेवाओं के प्रति हमारी समझ को और अधिक सुदृढ़ किया तथा हमारे इस विश्वास को मजबूत किया कि स्थानीय स्तर पर विकसित तकनीक जनकल्याण में सार्थक योगदान दे सकती है।',
            'इन पहलों के दौरान प्राप्त मार्गदर्शन एवं प्रोत्साहन आज भी हमें जिम्मेदार, सुलभ एवं जनहितकारी डिजिटल समाधान विकसित करने की प्रेरणा देता है।',
          ]
        : const [
            'Our journey of developing meaningful technology for Chittorgarh extends beyond Nyaya Setu.',
            'Through our previous work on the Digital Jan Sunwai Portal initiative, ChittorTech had the opportunity to contribute towards making public grievance redressal more accessible through technology.',
            'The experience strengthened our understanding of citizen-centric digital services and reinforced our belief that locally developed technology can contribute meaningfully to public welfare.',
            'The guidance and encouragement received during these initiatives continue to inspire our commitment to developing responsible, accessible, and purpose-driven digital solutions.',
          ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tokens.forestBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.memory_rounded,
                    size: 20,
                    color: tokens.forest,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isHi
                        ? 'पूर्व तकनीकी सहयोग एवं अनुभव'
                        : 'PREVIOUS TECHNOLOGY COLLABORATION',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: tokens.terracotta,
                      letterSpacing: isHi ? 0 : 0.7,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              isHi
                  ? 'डिजिटल नवाचार की साझा यात्रा'
                  : 'A Shared Journey of Digital Innovation',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: tokens.navy,
              ),
            ),
            const SizedBox(height: 10),
            ...paras.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  p,
                  style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RanksSectionCard extends StatelessWidget {
  const _RanksSectionCard({required this.isHi});

  final bool isHi;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final paras = isHi
        ? const [
            'चित्तौड़गढ़ पुलिस के प्रत्येक पद और उत्तरदायित्व से जुड़े समस्त अधिकारियों व कर्मियों के प्रति हम अपनी सच्ची कृतज्ञता व्यक्त करते हैं।',
            'वरिष्ठ नेतृत्व से लेकर क्षेत्रीय अधिकारियों, थाना कर्मियों, अन्वेषण अधिकारियों, हेड कांस्टेबल, कांस्टेबल और सहयोगी स्टाफ तक — समाज के प्रति उनके समर्पण, कर्तव्यनिष्ठा और सेवा भाव को हम सादर नमन करते हैं।',
            'हम उन सभी के प्रति विशेष रूप से आभारी हैं जिन्होंने अपना अमूल्य समय, अनुभव और व्यावहारिक प्रतिक्रिया साझा कर दैनिक कार्यों में विधिक जानकारी की आवश्यकताओं को समझने में हमारी सहायता की।',
          ]
        : const [
            'Our sincere appreciation extends to all officers and personnel of Chittorgarh Police, across every rank and responsibility.',
            'From senior leadership to field officers, police station personnel, investigating officers, head constables, constables, and supporting staff, we recognize their dedication, commitment, and service to society.',
            'We are particularly grateful to those who shared their time, experiences, and practical feedback, helping us better understand the everyday challenges of accessing legal information.',
          ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHi ? 'चित्तौड़गढ़ पुलिस बल' : 'CHITTORGARH POLICE FORCE',
              style: theme.textTheme.labelSmall?.copyWith(
                color: tokens.terracotta,
                letterSpacing: isHi ? 0 : 0.7,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isHi
                  ? 'प्रत्येक पद व पुलिस कर्मी के प्रति हमारा आभार'
                  : 'Our Gratitude Extends to Every Rank',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: tokens.navy,
              ),
            ),
            const SizedBox(height: 10),
            ...paras.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  p,
                  style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: tokens.parchment,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border(left: BorderSide(color: tokens.gold, width: 3)),
              ),
              child: Text(
                isHi
                    ? 'प्रत्येक दृष्टिकोण महत्वपूर्ण है। प्रत्येक योगदान अमूल्य है।'
                    : 'Every perspective matters. Every contribution is valued.',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: tokens.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClosingAndDisclaimerCard extends StatelessWidget {
  const _ClosingAndDisclaimerCard({required this.isHi});

  final bool isHi;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHi ? 'प्रतिबद्धता एवं समापन संदेश' : 'COMMITMENT & CLOSING NOTE',
              style: theme.textTheme.labelSmall?.copyWith(
                color: tokens.terracotta,
                letterSpacing: isHi ? 0 : 0.7,
              ),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: isHi ? 'उद्देश्यपूर्ण तकनीक। ' : 'Technology with Purpose. ',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: tokens.navy,
                    ),
                  ),
                  TextSpan(
                    text: isHi ? 'सम्मान सहित आभार।' : 'Gratitude with Respect.',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: tokens.terracotta,
                      fontStyle: isHi ? FontStyle.normal : FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isHi
                  ? 'चित्तौड़टेक में हमारा मानना है कि सार्थक तकनीकी नवाचार की शुरुआत व्यावहारिक अनुभव रखने वाले लोगों की बात सुनने, समझने और उनसे सीखने से होती है।'
                  : 'At ChittorTech, we believe that meaningful technological innovation begins with listening, understanding, and learning from people with practical experience.',
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
            ),
            const SizedBox(height: 8),
            Text(
              isHi
                  ? 'न्याय सेतु सभी नागरिकों, विद्यार्थियों और विधिक क्षेत्र से जुड़े लोगों के लिए कानून की जानकारी को अधिक सुलभ, बोधगम्य और सुविधाजनक बनाने की हमारी प्रतिबद्धता का प्रतीक है।'
                  : 'Nyaya Setu reflects our commitment to making legal information more accessible, understandable, and convenient for everyone.',
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
            ),
            const SizedBox(height: 14),
            Divider(color: tokens.gold.withValues(alpha: 0.45), height: 1),
            const SizedBox(height: 14),
            Center(
              child: Column(
                children: [
                  Text(
                    isHi
                        ? 'नेतृत्व से प्रेरित। उद्देश्य के साथ निर्मित। जनसेवा को समर्पित।'
                        : 'Inspired by leadership. Built with purpose. Dedicated to the people.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: tokens.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isHi ? '— टीम चित्तौड़टेक' : '— Team ChittorTech',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: tokens.terracotta,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tokens.parchment,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: tokens.border),
              ),
              child: Text(
                isHi
                    ? 'यह आभार केवल बहुमूल्य समय, व्यावहारिक सुझावों और प्रतिक्रिया के लिए चित्तौड़टेक की कृतज्ञता व्यक्त करता है। न्याय सेतु चित्तौड़टेक द्वारा स्वतंत्र रूप से विकसित एक शैक्षिक और विधिक संदर्भ संसाधन है। यह आभार किसी भी प्रकार की आधिकारिक साझेदारी, सरकारी संबद्धता, पुलिस समर्थन या संस्थागत स्वीकृति का संकेत नहीं देता है।'
                    : "This acknowledgement expresses ChittorTech's gratitude for valuable time, practical insights, and feedback. Nyaya Setu is an independently developed educational and legal reference resource by ChittorTech. This acknowledgement does not constitute or imply any official partnership, government affiliation, police endorsement, or institutional approval.",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
