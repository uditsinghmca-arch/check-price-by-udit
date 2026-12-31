import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

Future<void> openStoreUrl(BuildContext context, String url, String storeName) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open $storeName link on this device'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Opening $storeName: $url'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class PlatformBadge extends StatelessWidget {
  const PlatformBadge({
    super.key,
    required this.platform,
    this.size = 42,
    this.showLightning = true,
  });

  final StorePlatform platform;
  final double size;
  final bool showLightning;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: platform.brandColor,
            borderRadius: BorderRadius.circular(size * 0.3),
            boxShadow: [
              BoxShadow(
                color: platform.brandColor.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            platform.initials,
            style: TextStyle(
              color: platform.accentTextColor,
              fontWeight: FontWeight.w900,
              fontSize: size * 0.34,
              letterSpacing: -0.4,
            ),
          ),
        ),
        if (showLightning && platform.isQuick)
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                color: AppColors.quickAccent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                size: 10,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

class ProductHeroIcon extends StatelessWidget {
  const ProductHeroIcon({
    super.key,
    required this.iconName,
    required this.accentColor,
    this.size = 58,
    this.imageUrl,
  });

  final String iconName;
  final Color accentColor;
  final double size;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withValues(alpha: 0.14),
            accentColor.withValues(alpha: 0.28),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Icon(iconForKey(iconName), color: accentColor, size: size * 0.52),
              ),
            )
          : Center(
              child: Icon(iconForKey(iconName), color: accentColor, size: size * 0.52),
            ),
    );
  }
}

class ProductSummaryCard extends StatelessWidget {
  const ProductSummaryCard({
    super.key,
    required this.product,
    required this.includeFees,
    required this.isWishlisted,
    required this.onTap,
    required this.onToggleWishlist,
  });

  final ProductDeal product;
  final bool includeFees;
  final bool isWishlisted;
  final VoidCallback onTap;
  final VoidCallback onToggleWishlist;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final best = includeFees ? product.bestOverallOffer : product.bestListedOffer;
    final quick = product.bestQuickOffer;
    final savings = product.maxSavingsAcrossStores;
    final isDirectOnly = product.dataSource == DataSourceKind.directSearchOnly;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductHeroIcon(
                    iconName: product.iconName,
                    accentColor: product.accentColor,
                    imageUrl: product.imageUrl,
                    size: 56,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: onToggleWishlist,
                              icon: Icon(
                                isWishlisted
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isWishlisted
                                    ? AppColors.danger
                                    : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                                size: 20,
                              ),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${product.unitOrVariant} · ${product.availableOffers.length} stores',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (isDirectOnly)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Tap to view PIN availability & live price setup',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isDark ? const Color(0xFF69E2C4) : AppColors.primaryDark,
                              ),
                            ),
                          )
                        else if (best != null)
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                formatInr(includeFees ? best.effectivePrice : best.price),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              if (best.mrp > best.price)
                                Text(
                                  formatInr(best.mrp),
                                  style: TextStyle(
                                    fontSize: 12,
                                    decoration: TextDecoration.lineThrough,
                                    color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                                  ),
                                ),
                              if (best.discountPercent > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${best.discountPercent}% OFF',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? const Color(0xFF69E2C4) : AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                              if (product.isNearAllTimeLow)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF3A2910) : AppColors.quickSoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'LOWEST',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.quickAccent,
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
              if (!isDirectOnly && (best != null || quick != null)) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (best != null)
                      Expanded(
                        child: _MiniComparePill(
                          label: 'Cheapest',
                          platformName: best.platform.shortName,
                          detail: best.etaLabel,
                          priceText: formatInr(includeFees ? best.effectivePrice : best.price),
                          color: isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft,
                          accentColor: isDark ? const Color(0xFF69E2C4) : AppColors.primaryDark,
                          icon: Icons.workspace_premium_rounded,
                        ),
                      ),
                    if (best != null && quick != null && quick.platform.id != best.platform.id)
                      const SizedBox(width: 8),
                    if (quick != null && (best == null || quick.platform.id != best.platform.id))
                      Expanded(
                        child: _MiniComparePill(
                          label: 'Fastest',
                          platformName: quick.platform.shortName,
                          detail: quick.etaLabel,
                          priceText: formatInr(includeFees ? quick.effectivePrice : quick.price),
                          color: isDark ? const Color(0xFF342510) : AppColors.quickSoft,
                          accentColor: AppColors.quickAccent,
                          icon: Icons.bolt_rounded,
                        ),
                      ),
                  ],
                ),
                if (savings > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.savings_outlined, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Save up to ${formatInr(savings)} vs highest platform',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'Compare →',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniComparePill extends StatelessWidget {
  const _MiniComparePill({
    required this.label,
    required this.platformName,
    required this.detail,
    required this.priceText,
    required this.color,
    required this.accentColor,
    required this.icon,
  });

  final String label;
  final String platformName;
  final String detail;
  final String priceText;
  final Color color;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: accentColor),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label · $platformName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
                Text(
                  '$priceText  ·  $detail',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.offer,
    required this.includeFees,
    required this.isBestPrice,
    required this.isFastest,
    required this.directSearchOnly,
  });

  final PlatformOffer offer;
  final bool includeFees;
  final bool isBestPrice;
  final bool isFastest;
  final bool directSearchOnly;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final available = offer.isAvailable;
    final borderColor = isBestPrice && available
        ? AppColors.primary
        : (isFastest && available
            ? AppColors.quickAccent
            : (isDark ? AppColors.darkBorder : AppColors.lightBorder));

    return Opacity(
      opacity: available ? 1.0 : 0.62,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: (isBestPrice || isFastest) && available ? 1.5 : 1.0,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((isBestPrice || isFastest || offer.isLivePrice) && available) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (isBestPrice)
                      _TagBadge(
                        label: 'BEST DEAL',
                        icon: Icons.workspace_premium_rounded,
                        bg: AppColors.primary,
                        fg: Colors.white,
                      ),
                    if (isFastest)
                      _TagBadge(
                        label: 'FASTEST AT PIN',
                        icon: Icons.bolt_rounded,
                        bg: AppColors.quickAccent,
                        fg: Colors.white,
                      ),
                    if (offer.isLivePrice)
                      _TagBadge(
                        label: 'LIVE',
                        icon: Icons.wifi_rounded,
                        bg: isDark ? const Color(0xFF1F3647) : const Color(0xFFE3F2FD),
                        fg: const Color(0xFF1565C0),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlatformBadge(platform: offer.platform, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.platform.name,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  offer.isQuickDelivery
                                      ? Icons.bolt_rounded
                                      : Icons.local_shipping_outlined,
                                  size: 13.5,
                                  color: offer.isQuickDelivery && available
                                      ? AppColors.quickAccent
                                      : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  offer.etaLabel,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: offer.isQuickDelivery && available
                                        ? AppColors.quickAccent
                                        : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                                  ),
                                ),
                              ],
                            ),
                            if (offer.distanceKm != null && available)
                              Text(
                                '${offer.distanceKm} km away',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                                ),
                              ),
                            if (offer.rating > 0)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star_rounded, size: 13.5, color: Color(0xFFF59E0B)),
                                  Text(
                                    offer.rating.toStringAsFixed(1),
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: !available
                                ? (isDark ? const Color(0xFF2B1C1C) : AppColors.dangerSoft)
                                : (offer.explicitStockKnown
                                    ? (isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft)
                                    : (isDark ? const Color(0xFF222E2B) : AppColors.lightBg)),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                !available
                                    ? Icons.cancel_outlined
                                    : (offer.explicitStockKnown
                                        ? Icons.check_circle_rounded
                                        : Icons.location_searching_rounded),
                                size: 12,
                                color: !available
                                    ? AppColors.danger
                                    : (offer.explicitStockKnown
                                        ? AppColors.primary
                                        : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  offer.availabilityBadgeText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: !available
                                        ? AppColors.danger
                                        : (offer.explicitStockKnown
                                            ? (isDark ? const Color(0xFF69E2C4) : AppColors.primaryDark)
                                            : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!directSearchOnly && available)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatInr(includeFees ? offer.effectivePrice : offer.price),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (offer.mrp > offer.price)
                          Text(
                            '${formatInr(offer.mrp)} (${offer.discountPercent}% off)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    )
                  else if (!directSearchOnly && !available && offer.price > 0)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatInr(offer.price),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                          ),
                        ),
                        const Text(
                          'Unavailable',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              if (!available && offer.unavailabilityReason != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2B1C1C) : AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.danger),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          offer.unavailabilityReason!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (available && !directSearchOnly) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _FeeChip(
                      text: offer.totalFees <= 0
                          ? 'Free delivery'
                          : 'Listed ${formatInr(offer.price)} + ${formatInr(offer.totalFees)} fee',
                    ),
                    if (offer.offerNote != null && offer.offerNote!.isNotEmpty)
                      _FeeChip(text: offer.offerNote!),
                  ],
                ),
              ],
              if (offer.bankOffer != null && offer.bankOffer!.isNotEmpty && available) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.credit_card_rounded, size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          offer.bankOffer!,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? const Color(0xFF69E2C4) : AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: !available
                      ? (isDark ? const Color(0xFF2B1C1C) : AppColors.dangerSoft)
                      : (directSearchOnly
                          ? (isDark ? const Color(0xFF1F2B28) : AppColors.lightBg)
                          : (isDark ? const Color(0xFF16312A) : AppColors.primarySoft)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      !available
                          ? Icons.inventory_2_outlined
                          : (directSearchOnly
                              ? Icons.hourglass_bottom_rounded
                              : Icons.verified_outlined),
                      size: 15,
                      color: !available
                          ? AppColors.danger
                          : (directSearchOnly
                              ? (isDark ? AppColors.darkSubtext : AppColors.lightSubtext)
                              : AppColors.primary),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        !available
                            ? 'Stock: ${offer.availabilityBadgeText}'
                            : (directSearchOnly
                                ? 'Stock: ${offer.availabilityBadgeText}'
                                : 'Stock: ${offer.availabilityBadgeText} · ${includeFees ? "Total" : "Listed"} ${formatInr(includeFees ? offer.effectivePrice : offer.price)}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: !available
                              ? AppColors.danger
                              : (directSearchOnly
                                  ? (isDark ? AppColors.darkText : AppColors.lightText)
                                  : (isDark ? const Color(0xFF69E2C4) : AppColors.primaryDark)),
                        ),
                      ),
                    ),
                    if (directSearchOnly)
                      Text(
                        'Price: API needed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagBadge extends StatelessWidget {
  const _TagBadge({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeeChip extends StatelessWidget {
  const _FeeChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2B28) : AppColors.lightBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
        ),
      ),
    );
  }
}

class PriceHistorySparkline extends StatelessWidget {
  const PriceHistorySparkline({
    super.key,
    required this.prices,
    this.targetPrice,
  });

  final List<double> prices;
  final double? targetPrice;

  @override
  Widget build(BuildContext context) {
    if (prices.length < 2) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final minP = prices.reduce(math.min);
    final maxP = prices.reduce(math.max);
    final avgP = prices.reduce((a, b) => a + b) / prices.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart_rounded, size: 18, color: AppColors.primary),
                const SizedBox(width: 6),
                const Text(
                  '30-Day Price Trend',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  '${prices.length} snapshots',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 92,
              width: double.infinity,
              child: CustomPaint(
                painter: _SparklinePainter(
                  prices: prices,
                  lineColor: AppColors.primary,
                  targetPrice: targetPrice,
                  gridColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _StatMini(label: 'Lowest', value: formatInr(minP), highlight: true)),
                Expanded(child: _StatMini(label: 'Average', value: formatInr(avgP))),
                Expanded(child: _StatMini(label: 'Highest', value: formatInr(maxP))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  const _StatMini({required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: highlight ? AppColors.primary : null,
          ),
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.prices,
    required this.lineColor,
    required this.gridColor,
    this.targetPrice,
  });

  final List<double> prices;
  final Color lineColor;
  final Color gridColor;
  final double? targetPrice;

  @override
  void paint(Canvas canvas, Size size) {
    final allValues = [
      ...prices,
      if (targetPrice != null && targetPrice! > 0) targetPrice!,
    ];
    final minVal = allValues.reduce(math.min);
    final maxVal = allValues.reduce(math.max);
    final range = (maxVal - minVal).abs() < 1 ? 1.0 : (maxVal - minVal);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final y = size.height * f;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    double mapY(double v) =>
        size.height - (((v - minVal) / range) * (size.height - 14)) - 7;

    if (targetPrice != null && targetPrice! > 0) {
      final ty = mapY(targetPrice!);
      final targetPaint = Paint()
        ..color = AppColors.quickAccent
        ..strokeWidth = 1.4;
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, ty),
          Offset(math.min(x + 4, size.width), ty),
          targetPaint,
        );
      }
    }

    final linePath = Path();
    final fillPath = Path();
    final step = size.width / (prices.length - 1);

    for (var i = 0; i < prices.length; i++) {
      final x = i * step;
      final y = mapY(prices[i]);
      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    final lastX = (prices.length - 1) * step;
    final lastY = mapY(prices.last);
    canvas.drawCircle(Offset(lastX, lastY), 5, Paint()..color = lineColor);
    canvas.drawCircle(Offset(lastX, lastY), 2.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.prices != prices ||
        oldDelegate.targetPrice != targetPrice ||
        oldDelegate.lineColor != lineColor;
  }
}
