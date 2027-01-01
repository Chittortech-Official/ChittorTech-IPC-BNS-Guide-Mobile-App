import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/external_launcher.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/tricolour_developer_footer.dart';

class AboutDeveloperScreen extends ConsumerStatefulWidget {
  const AboutDeveloperScreen({super.key});

  @override
  ConsumerState<AboutDeveloperScreen> createState() =>
      _AboutDeveloperScreenState();
}

class _AboutDeveloperScreenState extends ConsumerState<AboutDeveloperScreen> {
  final ScrollController _scrollController = ScrollController();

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

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final isHi = lang == AppLanguage.hi;

    final expertiseItems = isHi
        ? const [
            (
              Icons.phone_android_outlined,
              'वेब एवं मोबाइल ऐप विकास',
              'एंड्रॉइड मोबाइल ऐप्स, Google Play प्रकाशन, और आधुनिक वेब प्लेटफ़ॉर्म (Next.js, React, Node.js, SaaS)।',
            ),
            (
              Icons.psychology_outlined,
              'एआई एवं स्वचालन समाधान',
              'द्विभाषी एआई सहायक, वर्कफ़्लो ऑटोमेशन, RAG नॉलेज बेस तथा दस्तावेज़ OCR समाधान।',
            ),
            (
              Icons.account_balance_outlined,
              'ई-गवर्नेंस एवं नागरिक पोर्टल',
              'एंटरप्राइज ERP, कस्टम CRM, क्लाउड होस्टिंग, ईमेल सुरक्षा और नागरिक-केंद्रित डिजिटल पोर्टल।',
            ),
          ]
        : const [
            (
              Icons.phone_android_outlined,
              'Web & Mobile App Engineering',
              'Native & cross-platform Android mobile apps, Google Play publishing, and scalable web/SaaS platforms.',
            ),
            (
              Icons.psychology_outlined,
              'AI & Workflow Automation',
              'Bilingual AI assistants, RAG knowledge bases, OCR & document processing, and intelligent automation.',
            ),
            (
              Icons.account_balance_outlined,
              'Enterprise & Digital Portals',
              'Enterprise ERP, custom CRM, cloud DevOps, email security, and public-utility digital portals.',
            ),
          ];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'aboutDeveloperTitle')),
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
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Corporate Hero Card
                      StaggeredEntrance(
                        index: 0,
                        child: Card(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusCard),
                              border: Border(
                                top: BorderSide(color: tokens.gold, width: 3),
                              ),
                            ),
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: tokens.bg,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: tokens.borderStrong,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      AppConstants.officialLogoAsset,
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.contain,
                                      semanticLabel: AppConstants.developerName,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  AppConstants.developerName,
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    color: tokens.navy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isHi
                                      ? 'आईटी सेवाएँ, वेब एवं मोबाइल ऐप विकास'
                                      : 'IT Services, Web & Mobile App Development',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: tokens.goldText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.forestBg,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                    border: Border.all(
                                      color: tokens.forest.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Text(
                                    isHi
                                        ? 'भारत में निर्मित • Made in India'
                                        : 'Made in India',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: tokens.forest,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // 2. Independence Disclosure
                      StaggeredEntrance(
                        index: 1,
                        child: NoticeBanner(
                          tone: NoticeTone.gold,
                          icon: Icons.info_outline_rounded,
                          message: isHi
                              ? 'न्यायसेतु बाय चित्तौड़टेक एक स्वतंत्र रूप से विकसित विधिक संदर्भ एप्लिकेशन है। यह भारत सरकार, न्यायपालिका या किसी पुलिस विभाग का आधिकारिक ऐप नहीं है।'
                              : 'NyayaSetu by ChittorTech is an independently developed legal-reference application. It is not an official government, judiciary, or police application.',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // 3. About the Organization
                      StaggeredEntrance(
                        index: 2,
                        child: _SectionCard(
                          icon: Icons.business_outlined,
                          title: isHi ? 'संस्था का परिचय' : 'About the Organization',
                          body: isHi
                              ? 'ChittorTech एक भारतीय प्रौद्योगिकी कंपनी है जो विश्वसनीय मोबाइल एप्लिकेशन, वेब प्लेटफ़ॉर्म, एंटरप्राइज सॉफ्टवेयर और एआई-सक्षम डिजिटल समाधान बनाती है।'
                              : 'ChittorTech is an Indian technology company focused on building reliable mobile applications, web platforms, enterprise software, and AI-enabled digital solutions.',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // 4. Vision & Mission
                      StaggeredEntrance(
                        index: 3,
                        child: _SectionCard(
                          icon: Icons.flag_outlined,
                          title: isHi ? 'दृष्टिकोण एवं मिशन' : 'Vision & Mission',
                          body: isHi
                              ? 'सरल, तेज़ और सुलभ डिजिटल उत्पादों के माध्यम से उपयोगी जानकारी को हर नागरिक और पेशेवर तक पहुँचाना, ताकि जटिल प्रक्रियाएँ स्पष्ट और आसान बन सकें।'
                              : 'To deliver practical, fast, and dependable digital tools that make structured information accessible, clear, and usable for everyday citizens and field professionals.',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // 5. Purpose Behind NyayaSetu
                      StaggeredEntrance(
                        index: 4,
                        child: _SectionCard(
                          icon: Icons.gavel_outlined,
                          title: isHi
                              ? 'न्यायसेतु बाय चित्तौड़टेक बनाने का उद्देश्य'
                              : 'Commitment to Accessible Legal Reference',
                          body: isHi
                              ? 'भारतीय न्याय संहिता (BNS) 2023 लागू होने के बाद IPC 1860 और BNS 2023 के बीच धाराओं की तुलना और त्वरित खोज की आवश्यकता को देखते हुए यह पूर्णतः ऑफ़लाइन, द्विभाषी संदर्भ ऐप तैयार किया गया है।'
                              : 'Following the transition from IPC 1860 to BNS 2023, ChittorTech built this offline-first bilingual reference guide so law students, advocates, researchers, and citizens can look up provisions and mappings reliably anywhere.',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 6. Technology Expertise & Solutions
                      Text(
                        isHi
                            ? 'प्रमुख तकनीकी सेवाएँ एवं समाधान'
                            : 'Technology Expertise & Solutions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: tokens.navy,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ...expertiseItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: tokens.forestBg,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusSm,
                                      ),
                                    ),
                                    child: Icon(
                                      item.$1,
                                      size: 20,
                                      color: tokens.forest,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.$2,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(fontSize: 14.5),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.$3,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 7. Verified Contact & Official Website
                      Text(
                        isHi
                            ? 'आधिकारिक संपर्क विवरण'
                            : 'Official Contact Information',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: tokens.navy,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: Icon(
                                Icons.language_outlined,
                                color: tokens.forest,
                              ),
                              title: Text(
                                isHi ? 'आधिकारिक वेबसाइट' : 'Official Website',
                                style: theme.textTheme.bodySmall,
                              ),
                              subtitle: Text(
                                'https://chittortech.in',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: tokens.navy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: Icon(
                                Icons.open_in_new_rounded,
                                size: 18,
                                color: tokens.textMuted,
                              ),
                              onTap: () async {
                                final ok = await ExternalLauncher.openUrl(
                                  'https://chittortech.in',
                                );
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isHi
                                            ? 'ब्राउज़र नहीं खुल सका: https://chittortech.in'
                                            : 'Unable to open browser: https://chittortech.in',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                            Divider(color: tokens.border, height: 1),
                            ListTile(
                              leading: Icon(
                                Icons.email_outlined,
                                color: tokens.forest,
                              ),
                              title: Text(
                                isHi ? 'आधिकारिक ईमेल' : 'Official Email',
                                style: theme.textTheme.bodySmall,
                              ),
                              subtitle: Text(
                                'contact@chittortech.in',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: tokens.navy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: tokens.textMuted,
                              ),
                              onTap: () async {
                                await Clipboard.setData(
                                  const ClipboardData(
                                    text: 'contact@chittortech.in',
                                  ),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isHi
                                            ? 'ईमेल पता कॉपी किया गया: contact@chittortech.in'
                                            : 'Email copied: contact@chittortech.in',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                            Divider(color: tokens.border, height: 1),
                            ListTile(
                              leading: Icon(
                                Icons.phone_outlined,
                                color: tokens.forest,
                              ),
                              title: Text(
                                isHi ? 'संपर्क नंबर' : 'Contact Phone',
                                style: theme.textTheme.bodySmall,
                              ),
                              subtitle: Text(
                                '+91 75974 51057',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: tokens.navy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 8. Native Website Tricolour Footer (strictly on About Developer)
            const SizedBox(height: AppSpacing.sm),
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: tokens.forest),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 6),
            Text(body, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
