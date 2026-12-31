import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/deal_widgets.dart';
import '../widgets/pincode_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _keyController = TextEditingController();
  bool _obscureKey = true;
  bool _testingKey = false;
  bool _hydrated = false;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _saveKey(AppState state) async {
    await state.saveSerpApiKey(_keyController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _keyController.text.trim().isEmpty
              ? 'Cleared SerpApi key — using smart catalog & live store links'
              : 'Saved SerpApi key for live Google Shopping India prices',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _testKey(AppState state) async {
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste your SerpApi key first to test live connection.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _testingKey = true);
    try {
      final ok = await state.testSerpApiKey(key);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'SerpApi key verified! Live shopping search is ready.'
                : 'Could not verify key. Check the key or network connection.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connection failed while validating SerpApi key.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _testingKey = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!_hydrated) {
      _hydrated = true;
      _keyController.text = state.serpApiKey;
    }
    final matrix = state.quickMatrix;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          const Text(
            'Settings & Delivery Hub',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          // Active PIN Code & Quick Commerce Serviceability Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: AppColors.quickAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.pinCode.fullLabel,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${state.pinCode.tierBadge} · ${state.activeQuickCount}/${matrix.length} quick-delivery apps active',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.darkSubtext
                                    : AppColors.lightSubtext,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () => showPinCodeSheet(context),
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  const Text(
                    'Quick-Delivery Serviceability Matrix',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ...matrix.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          PlatformBadge(
                            platform: item.platform,
                            size: 32,
                            showLightning: false,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.platform.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  item.isServiceable
                                      ? '${item.distanceKm} km hub · Free delivery over ${formatInr(item.freeAbove.toDouble())}'
                                      : (item.reason ?? 'Not serviceable here'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? AppColors.darkSubtext
                                        : AppColors.lightSubtext,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: item.isServiceable
                                  ? (isDark ? const Color(0xFF1A3A32) : AppColors.primarySoft)
                                  : (isDark ? const Color(0xFF2B1C1C) : AppColors.dangerSoft),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.isServiceable ? item.etaLabel : 'Unavailable',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: item.isServiceable
                                    ? AppColors.primary
                                    : AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // SerpApi Live Price API Configuration
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cloud_sync_rounded, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Live Price API (SerpApi)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: state.hasLiveApiKey
                              ? AppColors.primarySoft
                              : AppColors.quickSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.hasLiveApiKey ? 'LIVE' : 'FALLBACK',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: state.hasLiveApiKey
                                ? AppColors.primaryDark
                                : AppColors.quickAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Connect a SerpApi key to fetch live Google Shopping India prices across Amazon, Flipkart, Croma, Myntra & more. Without a key, Check Price by Udit uses the smart catalog + direct store links.',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _keyController,
                    obscureText: _obscureKey,
                    decoration: InputDecoration(
                      labelText: 'SerpApi API Key',
                      hintText: 'Paste key from serpapi.com',
                      prefixIcon: const Icon(Icons.key_rounded),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscureKey = !_obscureKey),
                        icon: Icon(
                          _obscureKey ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _testingKey ? null : () => _testKey(state),
                          child: _testingKey
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Test Key'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _saveKey(state),
                          child: const Text('Save Key'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Preferences
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.receipt_long_outlined),
                  title: const Text(
                    'Include delivery & handling fees',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Compare true checkout price by default',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: state.includeDeliveryFees,
                  onChanged: state.setIncludeDeliveryFees,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.bolt_rounded, color: AppColors.quickAccent),
                  title: const Text(
                    'Highlight quick-delivery deals',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Surface 10–45 min options alongside cheapest price',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: state.preferQuickDelivery,
                  onChanged: state.setPreferQuickDelivery,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text(
                    'Dark Mode',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  value: state.darkMode,
                  onChanged: state.setDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // About
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.price_check_rounded, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Check Price by Udit',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.0 · India Price & Quick-Delivery Comparator\nCompares Amazon.in, Flipkart, Croma, Reliance Digital, Myntra, Ajio, Tata CLiQ, Blinkit, Zepto, Swiggy Instamart, Flipkart Minutes, BigBasket Now, JioMart Quick & Amazon Fresh.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                    ),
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
