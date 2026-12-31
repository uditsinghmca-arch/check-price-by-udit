import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/deal_widgets.dart';
import '../widgets/pincode_sheet.dart';
import 'product_detail_screen.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  int _segment = 0; // 0 = Alerts, 1 = Wishlist

  Future<void> _editAlert(BuildContext context, PriceAlert alert) async {
    final controller = TextEditingController(text: '${alert.targetPrice.round()}');
    final newTarget = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Target Price'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Alert below (₹)',
            helperText: 'Current best: ${formatInr(alert.currentBestPrice)}',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(controller.text.replaceAll(',', '').trim());
              if (val != null && val > 0) Navigator.of(ctx).pop(val);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newTarget != null && context.mounted) {
      final state = AppStateScope.of(context);
      final product = state.findProductById(alert.productId);
      if (product != null) {
        await state.addOrUpdateAlert(product: product, targetPrice: newTarget);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alerts = state.alerts;
    final wishlist = state.wishlistProducts;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Alerts & Saved',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                ),
                const PinCodePill(compact: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    icon: const Icon(Icons.notifications_active_outlined, size: 17),
                    label: Text('Alerts (${alerts.length})'),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: const Icon(Icons.favorite_border_rounded, size: 17),
                    label: Text('Saved (${wishlist.length})'),
                  ),
                ],
                selected: {_segment},
                onSelectionChanged: (set) => setState(() => _segment = set.first),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _segment == 0
                ? _buildAlertsList(context, state, alerts, isDark)
                : _buildWishlist(context, state, wishlist, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsList(
    BuildContext context,
    AppState state,
    List<PriceAlert> alerts,
    bool isDark,
  ) {
    if (alerts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.notifications_none_rounded, size: 44, color: AppColors.primary),
              const SizedBox(height: 10),
              const Text(
                'No price alerts yet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Open any product and tap "Set Price Alert" to track drops across stores and quick-delivery apps.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: alerts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final alert = alerts[index];
        final triggered = alert.isTriggered;
        final product = state.findProductById(alert.productId);

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: triggered
                  ? AppColors.primary
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              width: triggered ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: product == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductDetailScreen(product: product),
                      ),
                    );
                  },
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: triggered
                              ? AppColors.primary
                              : (isDark ? const Color(0xFF33240F) : AppColors.quickSoft),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              triggered
                                  ? Icons.check_circle_rounded
                                  : Icons.schedule_rounded,
                              size: 13,
                              color: triggered ? Colors.white : AppColors.quickAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              triggered
                                  ? 'TARGET HIT'
                                  : '${formatInr(alert.gapAmount)} ABOVE TARGET',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: triggered ? Colors.white : AppColors.quickAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Edit target',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _editAlert(context, alert),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Delete alert',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => state.deleteAlert(alert.id),
                        icon: const Icon(Icons.delete_outline_rounded, size: 19),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    alert.productTitle,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Target Price',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                              ),
                            ),
                            Text(
                              formatInr(alert.targetPrice),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Best Now (${alert.bestPlatformName})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                              ),
                            ),
                            Text(
                              formatInr(alert.currentBestPrice),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: triggered ? AppColors.primary : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWishlist(
    BuildContext context,
    AppState state,
    List<ProductDeal> wishlist,
    bool isDark,
  ) {
    if (wishlist.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.favorite_border_rounded, size: 44, color: AppColors.danger),
              const SizedBox(height: 10),
              const Text(
                'Your saved list is empty',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the heart on any product to track its best overall and fastest delivery prices at your PIN code.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: wishlist.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = wishlist[index];
        return ProductSummaryCard(
          product: product,
          includeFees: state.includeDeliveryFees,
          isWishlisted: true,
          onToggleWishlist: () => state.toggleWishlist(product.id),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            );
          },
        );
      },
    );
  }
}
