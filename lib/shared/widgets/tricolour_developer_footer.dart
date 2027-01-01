import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/external_launcher.dart';

/// Native Flutter reproduction of the ChittorTech Nyaya Setu website's
/// Indian Tricolour footer (`SiteFooter` in `site/app/demos.jsx` & `globals.css`).
/// Used strictly on [AboutDeveloperScreen].
class TricolourDeveloperFooter extends StatefulWidget {
  const TricolourDeveloperFooter({
    super.key,
    required this.lang,
    this.onBackToTop,
  });

  final AppLanguage lang;
  final VoidCallback? onBackToTop;

  @override
  State<TricolourDeveloperFooter> createState() =>
      _TricolourDeveloperFooterState();
}

class _TricolourDeveloperFooterState extends State<TricolourDeveloperFooter> {
  static const String _siteUrl = 'https://chittortech.in/';
  static const String _portalUrl = 'https://nyayasetu.chittortech.in/';
  static const String _playUrl =
      'https://play.google.com/store/apps/details?id=com.chittortech.police_legal_assistant';

  bool _copied = false;

  Future<void> _openExternal(String url, String fallbackLabel) async {
    final ok = await ExternalLauncher.openUrl(url);
    if (!ok && mounted) {
      final isHi = widget.lang == AppLanguage.hi;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isHi
                ? 'लिंक नहीं खुल सका: $fallbackLabel'
                : 'Unable to open link: $fallbackLabel',
          ),
        ),
      );
    }
  }

  Future<void> _copyPortalLink() async {
    await Clipboard.setData(const ClipboardData(text: _portalUrl));
    if (!mounted) return;
    setState(() => _copied = true);
    final isHi = widget.lang == AppLanguage.hi;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHi ? 'लिंक कॉपी हो गया: $_portalUrl' : 'Link copied: $_portalUrl',
        ),
      ),
    );
  }

  void _openPrivacySheet() {
    final isHi = widget.lang == AppLanguage.hi;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (ctx, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isHi ? 'गोपनीयता नीति' : 'Privacy policy',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: tokens.navy,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: isHi ? 'बंद करें' : 'Close',
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.only(top: 8),
                  children: _privacyPolicyBlocks(isHi).map((entry) {
                    if (entry.startsWith('## ')) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 4),
                        child: Text(
                          entry.substring(3),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: tokens.navy,
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        entry,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.text,
                          height: isHi ? 1.55 : 1.48,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _privacyPolicyBlocks(bool isHi) {
    if (isHi) {
      return const [
        'लागू होने की तारीख — 15 दिसंबर 2026',
        'डेवलपर — चित्तौड़टेक · न्यायसेतु बाय चित्तौड़टेक',
        'संपर्क — contact@chittortech.in',
        '## 1. इस ऐप के बारे में',
        'न्यायसेतु बाय चित्तौड़टेक एक स्वतंत्र, मुख्यतः ऑफ़लाइन काम करने वाला कानूनी संदर्भ ऐप है जिसमें IPC, BNS, CrPC, BNSS, IEA और BSA के प्रावधान पढ़े व खोजे जा सकते हैं। यह किसी सरकार, न्यायपालिका या पुलिस विभाग का आधिकारिक ऐप नहीं है।',
        '## 2. जानकारी और डेटा का प्रबंधन',
        'कानूनी संदर्भ डेटाबेस आपके डिवाइस पर केवल-पढ़ने के रूप में सुरक्षित रहता है। आपकी भाषा, खोज इतिहास और सहेजे गए बुकमार्क केवल आपके डिवाइस के निजी SQLite डेटाबेस में सहेजे जाते हैं।',
        '## 3. गोपनीयता गारंटी',
        'ऐप में खाता बनाना या लॉग इन करना आवश्यक नहीं है। इसमें कोई विज्ञापन, थर्ड-पार्टी ट्रैकर या एनालिटिक्स SDK नहीं है।',
        '## 4. संपर्क',
        'गोपनीयता से जुड़े प्रश्नों के लिए ईमेल: contact@chittortech.in · वेबसाइट: https://chittortech.in',
      ];
    }
    return const [
      'Effective date: 15 December 2026',
      'Developer: ChittorTech · NyayaSetu by ChittorTech',
      'Contact: contact@chittortech.in',
      '## 1. About this application',
      'NyayaSetu by ChittorTech is an independent, offline-first legal-reference application covering IPC, BNS, CrPC, BNSS, IEA, and BSA. It is not an official government, judiciary, or police application.',
      '## 2. Information and data handling',
      'The statutory reference database runs read-only on your device. Bookmarks, language preferences, and local history stay exclusively inside your private device SQLite storage.',
      '## 3. No accounts or ads',
      'No account or sign-in is required. The application contains no advertisements, no third-party ad SDKs, and no analytics trackers.',
      '## 4. Contact',
      'Email: contact@chittortech.in · Website: https://chittortech.in',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.lang == AppLanguage.hi;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final year = DateTime.now().year;

    const navyInk = Color(0xFF102840);
    const bodyInk = Color(0xFF2F4359);
    const subtitleInk = Color(0xFF364D66);

    final reportSubject = Uri.encodeComponent(
      isHi ? 'न्याय सेतु में सुधार' : 'Nyaya Setu correction',
    );
    final reportBody = Uri.encodeComponent(
      isHi
          ? 'कानून और धारा संख्या: \nसुझाया गया सुधार: \nस्रोत: '
          : 'Act and section number: \nSuggested correction: \nSource: ',
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFD9D0BE), width: 1.0),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.36, 0.64, 1.0],
          colors: [
            Color(0x38FF9933),
            Color(0xF5FFFFFF),
            Color(0xFAFFFFFF),
            Color(0x30138808),
          ],
        ),
      ),
      child: CustomPaint(
        painter: const _DottedTexturePainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Centered Indian Identity Header
                  Column(
                    children: [
                      const SizedBox(
                        width: 42,
                        height: 28,
                        child: CustomPaint(painter: _IndianFlagPainter()),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isHi
                            ? 'चित्तौड़गढ़ में निर्मित। भारत के लिए समर्पित।'
                            : 'Made in Chittorgarh. Built for India.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: navyInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isHi
                            ? 'भारतीय नवाचार · विधिक जागरूकता · डिजिटल सशक्तिकरण'
                            : 'Indian Innovation · Legal Awareness · Digital Empowerment',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: subtitleInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: navyInk.withValues(alpha: 0.12), height: 1),
                  const SizedBox(height: 18),

                  // 2. ChittorTech Brand Mark & Links Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD9D0BE)),
                        ),
                        child: Image.asset(
                          AppConstants.officialLogoAsset,
                          fit: BoxFit.contain,
                          semanticLabel: AppConstants.developerName,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHi ? 'चित्तौड़टेक' : 'ChittorTech',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: navyInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            isHi ? 'न्याय सेतु' : 'Nyaya Setu',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: tokens.terracotta,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Primary links
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      _FooterLinkButton(
                        label: 'chittortech.in',
                        color: navyInk,
                        onPressed: () => _openExternal(_siteUrl, _siteUrl),
                      ),
                      _FooterLinkButton(
                        label: isHi ? 'गोपनीयता नीति' : 'Privacy policy',
                        color: navyInk,
                        onPressed: _openPrivacySheet,
                      ),
                      _FooterLinkButton(
                        label: isHi ? 'गूगल प्ले' : 'Google Play',
                        color: navyInk,
                        onPressed: () => _openExternal(_playUrl, 'Google Play'),
                      ),
                    ],
                  ),
                  Divider(color: navyInk.withValues(alpha: 0.08), height: 12),

                  // Outreach action links
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _FooterActionChip(
                        icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                        label: _copied
                            ? (isHi ? 'कॉपी हो गया' : 'Copied')
                            : (isHi ? 'लिंक कॉपी करें' : 'Copy link'),
                        iconColor: tokens.terracotta,
                        textColor: bodyInk,
                        onPressed: _copyPortalLink,
                      ),
                      _FooterActionChip(
                        icon: Icons.mail_outline_rounded,
                        label: isHi ? 'संपर्क' : 'Contact',
                        iconColor: tokens.terracotta,
                        textColor: bodyInk,
                        onPressed: () => _openExternal(
                          'mailto:contact@chittortech.in',
                          'contact@chittortech.in',
                        ),
                      ),
                      _FooterActionChip(
                        icon: Icons.flag_outlined,
                        label: isHi ? 'त्रुटि बताएँ' : 'Report an error',
                        iconColor: tokens.terracotta,
                        textColor: bodyInk,
                        onPressed: () => _openExternal(
                          'mailto:contact@chittortech.in?subject=$reportSubject&body=$reportBody',
                          'contact@chittortech.in',
                        ),
                      ),
                      if (widget.onBackToTop != null)
                        _FooterActionChip(
                          icon: Icons.arrow_upward_rounded,
                          label: isHi ? 'ऊपर जाएँ' : 'Back to top',
                          iconColor: navyInk,
                          textColor: navyInk,
                          outlined: true,
                          onPressed: widget.onBackToTop!,
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Divider(color: navyInk.withValues(alpha: 0.12), height: 1),
                  const SizedBox(height: 14),

                  // 3. Disclaimer & Dynamic Copyright
                  Text(
                    isHi
                        ? 'चित्तौड़टेक का स्वतंत्र शैक्षिक संसाधन। कोई सरकारी संबद्धता या समर्थन नहीं है। केवल सामान्य जानकारी के लिए। कानूनी सलाह के लिए योग्य वकील से संपर्क करें।'
                        : 'Independent educational resource by ChittorTech. No government affiliation or endorsement. For general information only. Consult a qualified lawyer for legal advice.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: bodyInk,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isHi
                        ? '© $year चित्तौड़टेक। सर्वाधिकार सुरक्षित।'
                        : '© $year ChittorTech. All rights reserved.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: navyInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterLinkButton extends StatelessWidget {
  const _FooterLinkButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        minimumSize: const Size(44, 40),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _FooterActionChip extends StatelessWidget {
  const _FooterActionChip({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.onPressed,
    this.outlined = false,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: outlined
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF102840).withValues(alpha: 0.2),
                ),
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DottedTexturePainter extends CustomPainter {
  const _DottedTexturePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x11102840)
      ..style = PaintingStyle.fill;
    const step = 18.0;
    for (double y = 9; y < size.height; y += step) {
      for (double x = 9; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedTexturePainter oldDelegate) => false;
}

class _IndianFlagPainter extends CustomPainter {
  const _IndianFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(2.5));
    canvas.save();
    canvas.clipRRect(rrect);

    final bandH = size.height / 3;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, bandH),
      Paint()..color = const Color(0xFFFF9933),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, bandH, size.width, bandH),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, bandH * 2, size.width, bandH),
      Paint()..color = const Color(0xFF138808),
    );

    final center = Offset(size.width / 2, size.height / 2);
    final radius = bandH * 0.36;
    const navy = Color(0xFF000080);

    final ringPaint = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;
    canvas.drawCircle(center, radius, ringPaint);
    canvas.drawCircle(center, radius * 0.16, Paint()..color = navy);

    final spokePaint = Paint()
      ..color = navy
      ..strokeWidth = 0.45;
    for (var i = 0; i < 24; i++) {
      final angle = (i * math.pi) / 12;
      final end = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(center, end, spokePaint);
    }
    canvas.restore();

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0x38102840)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );
  }

  @override
  bool shouldRepaint(covariant _IndianFlagPainter oldDelegate) => false;
}

