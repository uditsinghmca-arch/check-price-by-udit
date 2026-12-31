import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/platforms_and_pincodes.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/deal_widgets.dart';
import '../widgets/pincode_sheet.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final ProductDeal product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  DealFilterMode _filter = DealFilterMode.all;
  DealSortMode _sort = DealSortMode.lowestTotal;
  bool? _localIncludeFees;

  ProductDeal _resolveProduct(AppState state) {
    // Re-hydrate catalog items whenever the user changes PIN code.
    return state.findProductById(widget.product.id) ?? widget.product;
  }

  Future<void> _showAlertDialog(BuildContext context, ProductDeal product) async {
    final best = product.bestOverallOffer;
    final defaultTarget = ((best?.effectivePrice ?? 1000) * 0.94).round();
    final controller = TextEditingController(text: '$defaultTarget');
    final saved = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Price Drop Alert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Current best: ${formatInr(best?.effectivePrice ?? 0)} on ${best?.platform.name ?? 'stores'}',
              style: const TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Notify me below (₹)',
                prefixText: '₹ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(controller.text.replaceAll(',', '').trim());
              if (val != null && val > 0) {
                Navigator.of(ctx).pop(val);
              }
            },
            child: const Text('Save Alert'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved != null && context.mounted) {
      await AppStateScope.of(context).addOrUpdateAlert(
        product: product,
        targetPrice: saved,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Price alert saved for ≤ ${formatInr(saved)}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _copyComparisonSummary(BuildContext context, ProductDeal product) async {
    final best = product.bestOverallOffer;
    final quick = product.bestQuickOffer;
    final lines = [
      'Check Price by Udit — ${product.title} (PIN ${product.pinCode})',
      if (best != null)
        '🏆 Best Deal: ${formatInr(best.effectivePrice)} on ${best.platform.name} (${best.etaLabel})',
      if (quick != null)
        '⚡ Fastest Quick Delivery: ${formatInr(quick.effectivePrice)} on ${quick.platform.name} (${quick.etaLabel})',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Deal summary copied to clipboard!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<PlatformOffer> _filterAndSort(List<PlatformOffer> offers, bool includeFees) {
    final filtered = offers.where((o) {
      return switch (_filter) {
        DealFilterMode.all => true,
        DealFilterMode.quickOnly => o.isQuickDelivery,
        DealFilterMode.standardOnly => !o.isQuickDelivery,
        DealFilterMode.inStockOnly => o.isAvailable,
      };
    }).toList();

    filtered.sort((a, b) {
      // Push unavailable offers to the bottom cleanly.
      if (a.isAvailable != b.isAvailable) {
        return a.isAvailable ? -1 : 1;
      }
      return switch (_sort) {
        DealSortMode.lowestTotal =>
          (includeFees ? a.effectivePrice : a.price)
              .compareTo(includeFees ? b.effectivePrice : b.price),
        DealSortMode.fastestDelivery => a.etaMinutes.compareTo(b.etaMinutes),
        DealSortMode.lowestListed => a.price.compareTo(b.price),
        DealSortMode.highestRating => b.rating.compareTo(a.rating),
      };
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final product = _resolveProduct(state);
    final includeFees = _localIncludeFees ?? state.includeDeliveryFees;
    final isDirectOnly = product.dataSource == DataSourceKind.directSearchOnly;

    final bestPriceOffer = includeFees ? product.bestOverallOffer : product.bestListedOffer;
    final fastestOffer = product.bestQuickOffer;
    final sortedOffers = _filterAndSort(product.offers, includeFees);
    final wishlisted = state.isWishlisted(product.id);
    final existingAlert = state.alerts
        .where((a) => a.productId == product.id)
        .cast<PriceAlert?>()
        .firstOrNull;

    final listedPlatformIds = product.offers.map((o) => o.platform.id).toSet();
    final extraPlatforms = StorePlatforms.all
        .where((p) => !listedPlatformIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Price Comparison',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Copy deal summary',
            onPressed: () => _copyComparisonSummary(context, product),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: 'Wishlist',
            onPressed: () => state.toggleWishlist(product.id),
            icon: Icon(
              wishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: wishlisted ? AppColors.danger : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          MediaQuery.paddingOf(context).bottom + 32,
        ),
        children: [
          if (isDirectOnly) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B2416) : AppColors.quickSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.quickAccent.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.bolt_rounded, color: AppColors.quickAccent, size: 18),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Turn on Live ₹ Prices & Stock Availability',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    state.hasLiveApiKey
                        ? 'No live API match was returned for "${product.title}" at PIN ${state.pinCode.pinCode}. Try adding the brand name (e.g. "OnePlus ${product.title}").'
                        : 'Right now you are seeing store links & PIN ${state.pinCode.pinCode} serviceability. Connect a free QuickCommerceAPI (100 credits) or SerpApi key in Settings to fetch real prices & exact stock counts right inside this app.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () {
                      state.setTab(3);
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.key_rounded, size: 16),
                    label: Text(
                      state.hasLiveApiKey
                          ? 'Manage Live Price APIs'
                          : 'Connect Free Live Price API →',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.quickAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
            ),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductHeroIcon(
                        iconName: product.iconName,
                        accentColor: product.accentColor,
                        imageUrl: product.imageUrl,
                        size: 68,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              product.unitOrVariant,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark
                                    ? AppColors.darkSubtext
                                    : AppColors.lightSubtext,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (product.rating > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF2E2613)
                                          : const Color(0xFFFFF8E1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 14,
                                          color: Color(0xFFF59E0B),
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${product.rating} (${formatCompactCount(product.reviewCount)})',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                InkWell(
                                  onTap: () => showPinCodeSheet(context),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF1A3A32)
                                          : AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.location_on_rounded,
                                          size: 13,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          'PIN ${state.pinCode.pinCode} · Change',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? const Color(0xFF69E2C4)
                                                : AppColors.primaryDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isDirectOnly) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showAlertDialog(context, product),
                            icon: Icon(
                              existingAlert != null
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_outlined,
                              size: 18,
                            ),
                            label: Text(
                              existingAlert != null
                                  ? 'Alert ≤ ${formatInr(existingAlert.targetPrice)}'
                                  : 'Set Price Alert',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (bestPriceOffer != null)
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => openStoreUrl(
                                context,
                                bestPriceOffer.url,
                                bestPriceOffer.platform.name,
                              ),
                              icon: const Icon(Icons.open_in_new_rounded, size: 17),
                              label: Text(
                                'Buy ${bestPriceOffer.platform.shortName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (!isDirectOnly && (bestPriceOffer != null || fastestOffer != null)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (bestPriceOffer != null)
                  Expanded(
                    child: _WinnerCard(
                      badge: 'CHEAPEST DEAL',
                      icon: Icons.workspace_premium_rounded,
                      color: AppColors.primary,
                      softBg: isDark ? const Color(0xFF14312A) : AppColors.primarySoft,
                      offer: bestPriceOffer,
                      includeFees: includeFees,
                    ),
                  ),
                if (bestPriceOffer != null && fastestOffer != null)
                  const SizedBox(width: 10),
                if (fastestOffer != null)
                  Expanded(
                    child: _WinnerCard(
                      badge: 'FASTEST AT PIN',
                      icon: Icons.bolt_rounded,
                      color: AppColors.quickAccent,
                      softBg: isDark ? const Color(0xFF33240F) : AppColors.quickSoft,
                      offer: fastestOffer,
                      includeFees: includeFees,
                    ),
                  ),
              ],
            ),
          ],
          if (!isDirectOnly && product.priceHistory30d.length >= 2) ...[
            const SizedBox(height: 12),
            PriceHistorySparkline(
              prices: product.priceHistory30d,
              targetPrice: existingAlert?.targetPrice,
            ),
          ],
          const SizedBox(height: 14),
          if (!isDirectOnly)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Include delivery & handling fee',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Ranks true checkout total instead of sticker price',
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: includeFees,
                    onChanged: (v) => setState(() => _localIncludeFees = v),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipBtn(
                  label: 'All (${product.offers.length})',
                  selected: _filter == DealFilterMode.all,
                  onTap: () => setState(() => _filter = DealFilterMode.all),
                ),
                const SizedBox(width: 8),
                _FilterChipBtn(
                  label: 'Quick 10–45m',
                  selected: _filter == DealFilterMode.quickOnly,
                  icon: Icons.bolt_rounded,
                  onTap: () => setState(() => _filter = DealFilterMode.quickOnly),
                ),
                const SizedBox(width: 8),
                _FilterChipBtn(
                  label: 'Standard 1–5d',
                  selected: _filter == DealFilterMode.standardOnly,
                  onTap: () => setState(() => _filter = DealFilterMode.standardOnly),
                ),
                const SizedBox(width: 8),
                _FilterChipBtn(
                  label: 'Available Now',
                  selected: _filter == DealFilterMode.inStockOnly,
                  onTap: () => setState(() => _filter = DealFilterMode.inStockOnly),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Platform Offers (${sortedOffers.length})',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              if (!isDirectOnly)
                DropdownButtonHideUnderline(
                  child: DropdownButton<DealSortMode>(
                    value: _sort,
                    isDense: true,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: DealSortMode.lowestTotal,
                        child: Text('Sort: Lowest Total'),
                      ),
                      DropdownMenuItem(
                        value: DealSortMode.fastestDelivery,
                        child: Text('Sort: Fastest'),
                      ),
                      DropdownMenuItem(
                        value: DealSortMode.lowestListed,
                        child: Text('Sort: Sticker Price'),
                      ),
                      DropdownMenuItem(
                        value: DealSortMode.highestRating,
                        child: Text('Sort: Top Rated'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _sort = v);
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (sortedOffers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No offers match this filter at PIN ${state.pinCode.pinCode}.',
                  style: TextStyle(
                    color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            ...sortedOffers.map((offer) {
              final isBest = !isDirectOnly &&
                  bestPriceOffer != null &&
                  offer.platform.id == bestPriceOffer.platform.id &&
                  offer.isAvailable;
              final isFast = !isDirectOnly &&
                  fastestOffer != null &&
                  offer.platform.id == fastestOffer.platform.id &&
                  offer.isAvailable;
              return OfferCard(
                offer: offer,
                includeFees: includeFees,
                isBestPrice: isBest,
                isFastest: isFast,
                directSearchOnly: isDirectOnly,
              );
            }),
          if (extraPlatforms.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Check More Stores Directly',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: extraPlatforms.map((platform) {
                return ActionChip(
                  avatar: PlatformBadge(
                    platform: platform,
                    size: 22,
                    showLightning: false,
                  ),
                  label: Text(platform.shortName),
                  onPressed: () => openStoreUrl(
                    context,
                    platform.buildSearchUrl(
                      product.title,
                      pinCode: state.pinCode.pinCode,
                    ),
                    platform.name,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _WinnerCard extends StatelessWidget {
  const _WinnerCard({
    required this.badge,
    required this.icon,
    required this.color,
    required this.softBg,
    required this.offer,
    required this.includeFees,
  });

  final String badge;
  final IconData icon;
  final Color color;
  final Color softBg;
  final PlatformOffer offer;
  final bool includeFees;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openStoreUrl(context, offer.url, offer.platform.name),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: softBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              formatInr(includeFees ? offer.effectivePrice : offer.price),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            Text(
              '${offer.platform.shortName} · ${offer.etaLabel}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipBtn extends StatelessWidget {
  const _FilterChipBtn({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14,
              color: selected ? Colors.white : AppColors.quickAccent,
            ),
            const SizedBox(width: 3),
          ],
          Text(label),
        ],
      ),
      selected: selected,
      showCheckmark: false,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: selected
            ? Colors.white
            : (isDark ? AppColors.darkText : AppColors.lightText),
      ),
      onSelected: (_) => onTap(),
    );
  }
}
