import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/debouncer.dart';
import '../../data/providers/app_providers.dart';
import '../../data/repositories/legal_repository.dart';
import '../../shared/widgets/section_mapping_card.dart';
import '../../shared/widgets/status_badges.dart';

/// Bidirectional IPC / BNS Converter with inline counterpart mappings.
class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  final TextEditingController _controller = TextEditingController();
  final Debouncer _debouncer = Debouncer(milliseconds: 140);

  String? _actFilter; // null = All, 'IPC_1860', 'BNS_2023'
  List<SectionWithMappings> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSections('');
  }

  @override
  void dispose() {
    _controller.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  Future<void> _loadSections(String query) async {
    setState(() => _loading = true);
    final repo = ref.read(legalRepositoryProvider);
    final results = await repo.searchSectionsWithMappings(
      query,
      actFilter: _actFilter,
      limit: 60,
    );
    if (mounted) {
      setState(() {
        _items = results;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(lang, 'featureConverterTitle')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: OfflineBadge(lang: lang),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _controller,
                      onChanged: (val) => _debouncer.run(() => _loadSections(val)),
                      decoration: InputDecoration(
                        hintText: AppStrings.get(lang, 'searchPlaceholder'),
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _controller.text.isNotEmpty
                            ? IconButton(
                                tooltip: AppStrings.get(lang, 'clearSearch'),
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _controller.clear();
                                  _loadSections('');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ChoiceChip(
                          label: Text(AppStrings.get(lang, 'filterAll')),
                          selected: _actFilter == null,
                          onSelected: (_) {
                            setState(() => _actFilter = null);
                            _loadSections(_controller.text);
                          },
                        ),
                        ChoiceChip(
                          label: const Text('IPC 1860'),
                          selected: _actFilter == 'IPC_1860',
                          onSelected: (_) {
                            setState(() => _actFilter = 'IPC_1860');
                            _loadSections(_controller.text);
                          },
                        ),
                        ChoiceChip(
                          label: const Text('BNS 2023'),
                          selected: _actFilter == 'BNS_2023',
                          onSelected: (_) {
                            setState(() => _actFilter = 'BNS_2023');
                            _loadSections(_controller.text);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator.adaptive())
                    : _items.isEmpty
                        ? EmptyStateView(
                            icon: Icons.search_off_rounded,
                            title: AppStrings.get(lang, 'noResultsTitle'),
                            subtitle: AppStrings.get(lang, 'noResultsBody'),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            itemCount: _items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              return SectionMappingCard(
                                item: item,
                                lang: lang,
                                onTap: () => context.push('/section/${item.section.id}'),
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
