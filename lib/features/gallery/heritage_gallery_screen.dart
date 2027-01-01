import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/external_launcher.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/tricolour_developer_footer.dart';
import 'heritage_gallery_data.dart';

/// Native offline heritage gallery displaying all eight Indian constitutional & judicial artworks.
class HeritageGalleryScreen extends ConsumerStatefulWidget {
  const HeritageGalleryScreen({super.key});

  @override
  ConsumerState<HeritageGalleryScreen> createState() =>
      _HeritageGalleryScreenState();
}

class _HeritageGalleryScreenState
    extends ConsumerState<HeritageGalleryScreen> {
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
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    // Decode comfortably up to ~960-1344 px width without bloating heap.
    final decodeWidth = (MediaQuery.sizeOf(context).width * dpr).round().clamp(720, 1344);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isHi ? 'चित्र दीर्घा' : 'Gallery',
          style: theme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: const [
          LanguageSwitcherAction(),
        ],
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _GalleryHeaderCard(isHi: isHi),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            sliver: SliverList.builder(
              itemCount: heritageGalleryEntries.length,
              itemBuilder: (context, itemIndex) {
                final item = heritageGalleryEntries[itemIndex];
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _GalleryEntryCard(
                        item: item,
                        index: itemIndex,
                        total: heritageGalleryEntries.length,
                        lang: lang,
                        decodeWidth: decodeWidth,
                        onExpand: () =>
                            _openFullscreenViewer(context, lang, itemIndex),
                        onOpenSource: () async {
                          final ok =
                              await ExternalLauncher.openUrl(item.sourceUrl);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: tokens.navy,
                                content: Text(
                                  isHi
                                      ? 'ब्राउज़र नहीं खुल सका: ${item.sourceUrl}'
                                      : 'Unable to open browser: ${item.sourceUrl}',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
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

  void _openFullscreenViewer(BuildContext context, AppLanguage lang, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _FullscreenGalleryViewer(
          initialIndex: initialIndex,
          lang: lang,
        ),
      ),
    );
  }
}

class _GalleryHeaderCard extends StatelessWidget {
  const _GalleryHeaderCard({required this.isHi});

  final bool isHi;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border(top: BorderSide(color: tokens.gold, width: 3)),
        ),
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHi
                  ? 'वास्तुकला एवं ऐतिहासिक संग्रह'
                  : 'ARCHITECTURAL & HISTORICAL ARCHIVE',
              style: theme.textTheme.labelSmall?.copyWith(
                color: tokens.terracotta,
                letterSpacing: isHi ? 0 : 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isHi
                  ? 'भारतीय विधिक एवं संवैधानिक विरासत'
                  : 'Indian Legal & Constitutional Heritage',
              style: theme.textTheme.headlineLarge?.copyWith(
                color: tokens.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isHi
                  ? 'भारत के न्याय, लोकतंत्र और संवैधानिक विरासत के संस्थानों की एक कलात्मक यात्रा।'
                  : "An artistic journey through India's institutions of justice, democracy and constitutional legacy.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.textMuted,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tokens.parchment,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border(left: BorderSide(color: tokens.forest, width: 3.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isHi
                        ? 'चित्तौड़टेक की एक रचनात्मक पहल'
                        : 'A Creative Initiative by ChittorTech',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: tokens.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isHi
                        ? 'चित्तौड़टेक की AI एवं रचनात्मक टीम द्वारा वास्तुकला की बारीकियों, कलात्मक उत्कृष्टता और आधुनिक तकनीक के माध्यम से भारत की विधिक एवं संवैधानिक विरासत को समर्पित विशेष चित्र संग्रह।'
                        : 'Meticulously crafted by ChittorTech’s AI & Creative Team, celebrating India’s legal and constitutional heritage through architectural detail, artistic excellence, and modern technology.',
                    style: theme.textTheme.bodySmall?.copyWith(color: tokens.text),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isHi
                        ? 'शैक्षिक एवं सांस्कृतिक उद्देश्य से प्रस्तुत। न्याय सेतु एक स्वतंत्र पहल है, जिसका दर्शाए गए संस्थानों से कोई आधिकारिक संबंध या समर्थन नहीं है।'
                        : 'Presented for educational and cultural appreciation. Nyaya Setu is an independent initiative, not affiliated with or endorsed by the institutions depicted.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryEntryCard extends StatelessWidget {
  const _GalleryEntryCard({
    required this.item,
    required this.index,
    required this.total,
    required this.lang,
    required this.decodeWidth,
    required this.onExpand,
    required this.onOpenSource,
  });

  final HeritageGalleryEntry item;
  final int index;
  final int total;
  final AppLanguage lang;
  final int decodeWidth;
  final VoidCallback onExpand;
  final VoidCallback onOpenSource;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final isHi = lang == AppLanguage.hi;
    final numBadge = '${(index + 1).toString().padLeft(2, '0')} / ${total.toString().padLeft(2, '0')}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: isHi
                ? 'पूर्ण स्क्रीन में देखें: ${item.name(lang)}'
                : 'Open fullscreen view: ${item.name(lang)}',
            child: InkWell(
              onTap: onExpand,
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: item.width / item.height,
                    child: Image.asset(
                      item.assetPath,
                      fit: BoxFit.cover,
                      cacheWidth: decodeWidth,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: item.semanticAlt(lang),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tokens.navy.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
                        border: Border.all(
                          color: tokens.gold.withValues(alpha: 0.6),
                          width: 0.8,
                        ),
                      ),
                      child: const Icon(
                        Icons.open_in_full_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 15, color: tokens.terracotta),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.place(lang),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: tokens.terracotta,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: tokens.parchment,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
                        border: Border.all(color: tokens.borderStrong, width: 0.8),
                      ),
                      child: Text(
                        numBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: tokens.goldText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.name(lang),
                  style: theme.textTheme.headlineMedium?.copyWith(color: tokens.navy),
                ),
                const SizedBox(height: 4),
                Text(
                  item.dates(lang),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.goldText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  item.intro(lang),
                  style: theme.textTheme.bodyMedium?.copyWith(color: tokens.text),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tokens.parchment,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border(left: BorderSide(color: tokens.forest, width: 3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHi
                            ? 'विधिक एवं संवैधानिक महत्व'
                            : 'Legal & Constitutional Significance',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: tokens.forest,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.significance(lang),
                        style: theme.textTheme.bodySmall?.copyWith(color: tokens.text),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                PressScale(
                  child: OutlinedButton.icon(
                    onPressed: onOpenSource,
                    icon: Icon(Icons.open_in_new_rounded, size: 16, color: tokens.navy),
                    label: Text(
                      '${isHi ? 'आधिकारिक स्रोत:' : 'Official Source:'} ${item.sourceLabel(lang)}',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isHi
                      ? 'AI-निर्मित कलात्मक चित्रण · आधिकारिक छायाचित्र नहीं'
                      : 'AI-generated artistic interpretation · Not an official photograph',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FullscreenGalleryViewer extends StatefulWidget {
  const _FullscreenGalleryViewer({
    required this.initialIndex,
    required this.lang,
  });

  final int initialIndex;
  final AppLanguage lang;

  @override
  State<_FullscreenGalleryViewer> createState() => _FullscreenGalleryViewerState();
}

class _FullscreenGalleryViewerState extends State<_FullscreenGalleryViewer>
    with SingleTickerProviderStateMixin {
  late int _index;
  final TransformationController _txController = TransformationController();
  late final AnimationController _zoomAnimController;
  Animation<Matrix4>? _zoomAnimation;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_zoomAnimation != null) {
          _txController.value = _zoomAnimation!.value;
        }
      });
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    _txController.dispose();
    super.dispose();
  }

  void _step(int delta) {
    _zoomAnimController.stop();
    _txController.value = Matrix4.identity();
    setState(() {
      _index = (_index + delta + heritageGalleryEntries.length) %
          heritageGalleryEntries.length;
    });
  }

  void _handleDoubleTap() {
    final currentScale = _txController.value.getMaxScaleOnAxis();
    final targetMatrix = Matrix4.identity();
    if (currentScale <= 1.05 && _doubleTapDetails != null) {
      final pos = _doubleTapDetails!.localPosition;
      const double targetScale = 2.4;
      targetMatrix
        ..translateByDouble(-pos.dx * (targetScale - 1), -pos.dy * (targetScale - 1), 0, 1)
        ..scaleByDouble(targetScale, targetScale, 1, 1);
    }
    _zoomAnimation = Matrix4Tween(
      begin: _txController.value,
      end: targetMatrix,
    ).animate(
      CurvedAnimation(parent: _zoomAnimController, curve: Curves.easeOutCubic),
    );
    _zoomAnimController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final item = heritageGalleryEntries[_index];
    final lang = widget.lang;
    final isHi = lang == AppLanguage.hi;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final counter = isHi
        ? '${heritageGalleryEntries.length} में से ${_index + 1}'
        : '${_index + 1} of ${heritageGalleryEntries.length}';

    return Scaffold(
      backgroundColor: const Color(0xFF0A1420),
      appBar: AppBar(
        backgroundColor: tokens.navy,
        leading: IconButton(
          tooltip: isHi ? 'बंद करें' : 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '$counter · ${item.place(lang)}',
          style: theme.textTheme.titleSmall?.copyWith(color: Colors.white),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: isHi ? 'पिछली कलाकृति' : 'Previous artwork',
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => _step(-1),
          ),
          IconButton(
            tooltip: isHi ? 'अगली कलाकृति' : 'Next artwork',
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () => _step(1),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              key: const Key('gallery_zoom_surface'),
              onDoubleTapDown: (d) => _doubleTapDetails = d,
              onDoubleTap: _handleDoubleTap,
              child: InteractiveViewer(
                key: ValueKey('iv_${item.id}'),
                transformationController: _txController,
                minScale: 1.0,
                maxScale: 4.5,
                panEnabled: true,
                scaleEnabled: true,
                child: Center(
                  child: Image.asset(
                    item.assetPath,
                    fit: BoxFit.contain,
                    semanticLabel: item.semanticAlt(lang),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: tokens.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name(lang),
                    style: theme.textTheme.titleLarge?.copyWith(color: tokens.navy),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.dates(lang),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.goldText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isHi
                        ? 'ज़ूम करने के लिए दो बार टैप या पिंच करें · AI-निर्मित कलात्मक चित्रण'
                        : 'Pinch or double-tap to zoom · AI-generated artistic interpretation',
                    style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

