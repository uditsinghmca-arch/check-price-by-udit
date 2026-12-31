import 'package:material_ui/material_ui.dart';

import '../data/platforms_and_pincodes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

Future<void> showPinCodeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => const _PinCodeSheetBody(),
  );
}

class _PinCodeSheetBody extends StatefulWidget {
  const _PinCodeSheetBody();

  @override
  State<_PinCodeSheetBody> createState() => _PinCodeSheetBodyState();
}

class _PinCodeSheetBodyState extends State<_PinCodeSheetBody> {
  final _controller = TextEditingController();
  String? _errorText;
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitPin(String raw) async {
    final pin = raw.trim();
    if (!IndianPinCodes.isValidPinCode(pin)) {
      setState(() => _errorText = 'Enter a valid 6-digit Indian PIN code (e.g. 560034)');
      return;
    }
    setState(() {
      _errorText = null;
      _submitting = true;
    });
    final state = AppStateScope.of(context);
    try {
      final info = await state.updatePinCode(pin);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Delivery PIN set to ${info.fullLabel} · ${state.activeQuickCount} quick apps active',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString().replaceFirst('FormatException: ', '');
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final current = state.pinCode;
    final matrix = state.quickMatrix;
    final activeCount = matrix.where((m) => m.isServiceable).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Set Delivery PIN Code',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Checks Blinkit, Zepto, Instamart, BBNow & FK Minutes ETAs',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2B27) : AppColors.lightBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: AppColors.quickAccent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active: ${current.fullLabel}',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${current.tierBadge} · $activeCount of ${matrix.length} quick-delivery apps live',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _submitPin,
                    decoration: InputDecoration(
                      labelText: 'Enter 6-digit Indian PIN',
                      hintText: 'e.g. 560034',
                      counterText: '',
                      errorText: _errorText,
                      prefixIcon: const Icon(Icons.pin_drop_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: _submitting ? null : () => _submitPin(_controller.text),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Check',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Popular Delivery Hubs',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: IndianPinCodes.presets.take(12).map((pin) {
                final selected = pin.pinCode == current.pinCode;
                return ActionChip(
                  avatar: selected
                      ? const Icon(Icons.check_circle_rounded, size: 16, color: Colors.white)
                      : null,
                  label: Text('${pin.city} · ${pin.pinCode}'),
                  backgroundColor: selected
                      ? Theme.of(context).colorScheme.primary
                      : (isDark ? AppColors.darkCard : AppColors.lightBg),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : (isDark ? AppColors.darkText : AppColors.lightText),
                  ),
                  onPressed: () async {
                    await state.setPresetPinCode(pin);
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Switched to ${pin.fullLabel} · ${state.activeQuickCount} quick apps live',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Quick Commerce Availability (${current.pinCode})',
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
              children: matrix.map((item) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: item.isServiceable
                        ? (isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft)
                        : (isDark ? const Color(0xFF2B1C1C) : AppColors.dangerSoft),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.isServiceable ? Icons.bolt_rounded : Icons.block_rounded,
                        size: 14,
                        color: item.isServiceable ? AppColors.primary : AppColors.danger,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.isServiceable
                            ? '${item.platform.shortName} · ${item.etaLabel}'
                            : '${item.platform.shortName} · Off',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: item.isServiceable
                              ? (isDark ? const Color(0xFF69E2C4) : AppColors.primaryDark)
                              : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class PinCodePill extends StatelessWidget {
  const PinCodePill({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? const Color(0xFF1B2B26) : Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: () => showPinCodeSheet(context),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 12,
            vertical: compact ? 6 : 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 16,
                color: AppColors.quickAccent,
              ),
              const SizedBox(width: 4),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: compact ? 120 : 150),
                child: Text(
                  state.pinCode.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
