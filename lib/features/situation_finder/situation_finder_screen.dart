import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/legal_domain.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

class SituationFinderScreen extends ConsumerStatefulWidget {
  const SituationFinderScreen({super.key});

  @override
  ConsumerState<SituationFinderScreen> createState() => _SituationFinderScreenState();
}

class _SituationFinderScreenState extends ConsumerState<SituationFinderScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final domain = ref.watch(lawDomainProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final situationsAsync = ref.watch(situationsListProvider(_query));

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 48,
        titleSpacing: 4,
        centerTitle: false,
        leading: IconButton(
          tooltip: AppStrings.get(lang, 'menuTooltip'),
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTouchTarget,
            minHeight: AppSpacing.minTouchTarget,
          ),
          onPressed: AppShellScaffold.openDrawer,
          icon: const Icon(Icons.menu_rounded),
        ),
        title: Text(
          domain.situationsTitle(lang),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                ),
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      border: Border(
                        bottom: BorderSide(color: tokens.border, width: 1.0),
                      ),
                    ),
                    child: ElevatedSearchField(
                      controller: _controller,
                      hintText: AppStrings.get(lang, 'searchIncidentHint'),
                      clearTooltip: AppStrings.get(lang, 'clearSearch'),
                      onChanged: (val) => setState(() => _query = val),
                      onClear: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: MotionKit.dur(context, const Duration(milliseconds: 240)),
                  child: situationsAsync.when(
                    loading: () => const Center(
                      key: ValueKey('sit_loading'),
                      child: CircularProgressIndicator.adaptive(),
                    ),
                    error: (e, _) => Center(child: Text(e.toString())),
                    data: (items) {
                      if (items.isEmpty) {
                        return EmptyStateView(
                          key: ValueKey('sit_empty_${domain.name}'),
                          icon: Icons.explore_rounded,
                          title: domain == LegalDomain.offences
                              ? AppStrings.get(lang, 'noResultsTitle')
                              : AppStrings.get(lang, 'domainDatasetPendingTitle'),
                          subtitle: domain == LegalDomain.offences
                              ? AppStrings.get(lang, 'noResultsBody')
                              : AppStrings.get(lang, 'domainDatasetPendingBody'),
                        );
                      }
                      return ListView.separated(
                        key: ValueKey('sit_list_${_query}_${items.length}'),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: items.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          if (index == items.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.xs),
                              child: NoticeBanner(
                                tone: NoticeTone.green,
                                icon: Icons.shield_outlined,
                                message: AppStrings.get(lang, 'situationDisclaimer'),
                              ),
                            );
                          }
                          final item = items[index];
                          return StaggeredEntrance(
                            index: index < 8 ? index : 0,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.localizedTitle(lang),
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.localizedDescription(lang),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    PressScale(
                                      child: OutlinedButton(
                                        onPressed: () => context.push('/situations/${item.id}'),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                AppStrings.get(lang, 'potentiallyRelevant'),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(Icons.chevron_right_rounded, size: 18),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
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
