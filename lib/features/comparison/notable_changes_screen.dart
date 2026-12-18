import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/legal_domain.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/models/section_correspondence.dart';
import '../../data/providers/app_providers.dart';
import '../../shared/widgets/app_shell_scaffold.dart';
import '../../shared/widgets/motion_kit.dart';
import '../../shared/widgets/premium_ui_components.dart';
import '../../shared/widgets/status_badges.dart';

/// Dedicated "What Actually Changed?" screen matching Claude's handover:
/// Coloured 5px left bar per mapping type, 48dp scrollable filter chips, explicit status.
class NotableChangesScreen extends ConsumerStatefulWidget {
  const NotableChangesScreen({super.key});

  @override
  ConsumerState<NotableChangesScreen> createState() => _NotableChangesScreenState();
}

class _NotableChangesScreenState extends ConsumerState<NotableChangesScreen> {
  MappingType? _filterType;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final domain = ref.watch(lawDomainProvider);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final changesAsync = ref.watch(notableChangesProvider);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 48,
        titleSpacing: 4,
        centerTitle: false,
        leading: IconButton(
          tooltip: 'Menu',
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTouchTarget,
            minHeight: AppSpacing.minTouchTarget,
          ),
          onPressed: AppShellScaffold.openDrawer,
          icon: const Icon(Icons.menu_rounded),
        ),
        title: Text(
          domain.changesTitle(lang),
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
              Container(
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
                child: SingleRowFilterBar<MappingType?>(
                  options: [
                    FilterOption(value: null, label: AppStrings.get(lang, 'filterAll')),
                    FilterOption(
                      value: MappingType.oneToMany,
                      label: MappingType.oneToMany.label(lang),
                    ),
                    FilterOption(
                      value: MappingType.partial,
                      label: MappingType.partial.label(lang),
                    ),
                    FilterOption(
                      value: MappingType.newProvision,
                      label: MappingType.newProvision.label(lang),
                    ),
                  ],
                  selected: _filterType,
                  onSelected: (val) => setState(() => _filterType = val),
                ),
              ),
              Expanded(
                child: changesAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator.adaptive(),
                  ),
                  error: (e, _) => EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: AppStrings.get(lang, 'noResultsTitle'),
                    subtitle: e.toString(),
                  ),
                  data: (items) {
                    final filtered = _filterType == null
                        ? items
                        : items.where((c) => c.mappingType == _filterType).toList();
                    if (filtered.isEmpty) {
                      return EmptyStateView(
                        key: ValueKey('chg_empty_${domain.name}'),
                        icon: Icons.balance_rounded,
                        title: domain == LegalDomain.offences
                            ? AppStrings.get(lang, 'noResultsTitle')
                            : AppStrings.get(lang, 'domainDatasetPendingTitle'),
                        subtitle: domain == LegalDomain.offences
                            ? AppStrings.get(lang, 'noNotableChangesYet')
                            : AppStrings.get(lang, 'domainDatasetPendingBody'),
                      );
                    }

                    return ListView.separated(
                      key: ValueKey('chg_${_filterType?.name ?? 'all'}_${filtered.length}'),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: filtered.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        if (index == filtered.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: NoticeBanner(
                              tone: NoticeTone.gold,
                              icon: Icons.verified_user_outlined,
                              message: AppStrings.get(lang, 'noNotableChangesYet'),
                            ),
                          );
                        }
                        final corr = filtered[index];
                        final bnsSec = corr.bnsSection;
                        final ipcSec = corr.ipcSection;
                        final bnsLabel = bnsSec?.localizedCode(lang) ??
                            AppStrings.get(lang, 'omittedLabel');
                        final ipcLabel = ipcSec?.localizedCode(lang) ??
                            AppStrings.get(lang, 'newInBns');

                        final barColor = switch (corr.mappingType) {
                          MappingType.newProvision => tokens.bns,
                          MappingType.oneToOne => tokens.ipc,
                          _ => tokens.gold,
                        };

                        final card = Container(
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            border: Border.all(color: tokens.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            onTap: () => context.push('/comparison/${corr.id}', extra: corr),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(left: BorderSide(color: barColor, width: 5)),
                              ),
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      IdTag(
                                        label: bnsLabel,
                                        color: tokens.bns,
                                        bg: tokens.bnsBg,
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: tokens.textMuted,
                                      ),
                                      IdTag(
                                        label: ipcLabel,
                                        color: tokens.ipc,
                                        bg: tokens.ipcBg,
                                      ),
                                      MappingBadge(type: corr.mappingType, lang: lang),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    bnsSec?.localizedTitle(lang) ??
                                        ipcSec?.localizedTitle(lang) ??
                                        corr.localizedExplanation(lang),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );

                        return index < 8
                            ? StaggeredEntrance(index: index, child: card)
                            : card;
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
