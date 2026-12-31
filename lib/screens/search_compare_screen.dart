import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/platforms_and_pincodes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/deal_widgets.dart';
import '../widgets/pincode_sheet.dart';
import 'product_detail_screen.dart';

class SearchCompareScreen extends StatefulWidget {
  const SearchCompareScreen({super.key});

  @override
  State<SearchCompareScreen> createState() => _SearchCompareScreenState();
}

class _SearchCompareScreenState extends State<SearchCompareScreen> {
  final _controller = TextEditingController();
  bool _quickOnly = false;
  String _lastSyncedQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clipboard is empty. Copy any shopping URL or product name.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    _controller.text = text;
    await AppStateScope.of(context).runSearch(text);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (state.searchQuery != _lastSyncedQuery) {
      _lastSyncedQuery = state.searchQuery;
      if (_controller.text != state.searchQuery) {
        _controller.text = state.searchQuery;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
      }
    }

    final outcome = state.lastSearch;
    final rawProducts = outcome?.products ?? state.catalog;
    final displayProducts = _quickOnly
        ? rawProducts.where((p) => p.bestQuickOffer != null).toList()
        : rawProducts;
    final queryForLaunchers = (outcome?.resolvedQuery.isNotEmpty ?? false)
        ? outcome!.resolvedQuery
        : (_controller.text.trim().isNotEmpty ? _controller.text.trim() : 'iPhone 16');

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Compare Any Product',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const PinCodePill(compact: true),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (v) => state.runSearch(v),
                  decoration: InputDecoration(
                    hintText: 'Name, model, grocery item, or store URL…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_controller.text.isNotEmpty)
                          IconButton(
                            onPressed: () {
                              _controller.clear();
                              state.clearSearch();
                            },
                            icon: const Icon(Icons.close_rounded, size: 19),
                          ),
                        IconButton(
                          tooltip: 'Paste link',
                          onPressed: _pasteClipboard,
                          icon: const Icon(Icons.content_paste_go_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Quick Delivery Only'),
                      avatar: Icon(
                        Icons.bolt_rounded,
                        size: 16,
                        color: _quickOnly ? Colors.white : AppColors.quickAccent,
                      ),
                      selected: _quickOnly,
                      showCheckmark: false,
                      selectedColor: AppColors.quickAccent,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _quickOnly
                            ? Colors.white
                            : (isDark ? AppColors.darkText : AppColors.lightText),
                      ),
                      onSelected: (v) => setState(() => _quickOnly = v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Incl. Delivery Fee'),
                      selected: state.includeDeliveryFees,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: state.includeDeliveryFees
                            ? Colors.white
                            : (isDark ? AppColors.darkText : AppColors.lightText),
                      ),
                      onSelected: (v) => state.setIncludeDeliveryFees(v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: state.isSearching
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text(
                          'Checking platforms & quick-delivery hubs…',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (outcome != null && outcome.notice != null) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: outcome.isLive
                                ? (isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft)
                                : (isDark ? const Color(0xFF2B2416) : AppColors.quickSoft),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                outcome.isLive
                                    ? Icons.verified_rounded
                                    : Icons.info_outline_rounded,
                                size: 18,
                                color: outcome.isLive
                                    ? AppColors.primary
                                    : AppColors.quickAccent,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (outcome.extractedFromUrl && outcome.sourceDomain != null)
                                      Text(
                                        'Parsed "${outcome.resolvedQuery}" from ${outcome.sourceDomain}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    Text(
                                      outcome.notice!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.darkText
                                            : AppColors.lightText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (outcome == null && state.recentSearches.isNotEmpty) ...[
                        Text(
                          'Recent Searches',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: state.recentSearches.map((q) {
                            return InputChip(
                              label: Text(q),
                              onPressed: () {
                                _controller.text = q;
                                state.runSearch(q);
                              },
                              onDeleted: () => state.removeRecentSearch(q),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Direct live search launcher across all 14 stores
                      Text(
                        'Search "$queryForLaunchers" Live on Any Store',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: StorePlatforms.all.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final p = StorePlatforms.all[index];
                            return ActionChip(
                              avatar: PlatformBadge(
                                platform: p,
                                size: 22,
                                showLightning: false,
                              ),
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(p.shortName),
                                  if (p.isQuick) ...[
                                    const SizedBox(width: 3),
                                    const Icon(
                                      Icons.bolt_rounded,
                                      size: 13,
                                      color: AppColors.quickAccent,
                                    ),
                                  ],
                                ],
                              ),
                              onPressed: () => openStoreUrl(
                                context,
                                p.buildSearchUrl(
                                  queryForLaunchers,
                                  pinCode: state.pinCode.pinCode,
                                ),
                                p.name,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        outcome == null
                            ? 'All Compare-Ready Products'
                            : 'Results (${displayProducts.length})',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (displayProducts.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : AppColors.lightCard,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.bolt_outlined, size: 36, color: AppColors.quickAccent),
                              const SizedBox(height: 8),
                              const Text(
                                'No quick-delivery match here',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try turning off Quick Delivery Only or changing PIN ${state.pinCode.pinCode}.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...displayProducts.map(
                          (product) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ProductSummaryCard(
                              product: product,
                              includeFees: state.includeDeliveryFees,
                              isWishlisted: state.isWishlisted(product.id),
                              onToggleWishlist: () => state.toggleWishlist(product.id),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ProductDetailScreen(product: product),
                                  ),
                                );
                              },
                            ),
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
