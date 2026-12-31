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
  final _qcKeyController = TextEditingController();
  final _serpKeyController = TextEditingController();
  bool _obscureQc = true;
  bool _obscureSerp = true;
  bool _testingQc = false;
  bool _testingSerp = false;
  bool _hydrated = false;

  @override
  void dispose() {
    _qcKeyController.dispose();
    _serpKeyController.dispose();
    super.dispose();
  }

  String _cleanKey(String raw) {
    var k = raw.trim();
    k = k.replaceAll(RegExp(r'^(x-api-key|authorization)\s*:\s*', caseSensitive: false), '');
    k = k.replaceAll(RegExp(r'^bearer\s+', caseSensitive: false), '');
    k = k.replaceAll(RegExp(r'^api_key\s*=\s*', caseSensitive: false), '');
    k = k.replaceAll(RegExp(r'''^["']|["']$'''), '');
    k = k.replaceAll(RegExp(r'\s+'), '');
    return k;
  }

  Future<void> _saveQcKey(AppState state) async {
    final clean = _cleanKey(_qcKeyController.text);
    _qcKeyController.text = clean;
    await state.saveQuickCommerceKey(clean);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          clean.isEmpty
              ? 'Cleared QuickCommerceAPI key'
              : 'Saved QuickCommerceAPI key — tap "Test Key" to verify credits!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _testQcKey(AppState state) async {
    final key = _cleanKey(_qcKeyController.text);
    _qcKeyController.text = key;
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste your QuickCommerceAPI key first.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _testingQc = true);
    try {
      final (ok, msg) = await state.testQuickCommerceKey(key);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (ok) await state.saveQuickCommerceKey(key);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connection failed while validating QuickCommerceAPI key.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _testingQc = false);
    }
  }

  Future<void> _saveSerpKey(AppState state) async {
    await state.saveSerpApiKey(_serpKeyController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _serpKeyController.text.trim().isEmpty
              ? 'Cleared SerpApi key'
              : 'Saved SerpApi key — live Google Shopping IN enabled!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _testSerpKey(AppState state) async {
    final key = _serpKeyController.text.trim();
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste your SerpApi key first to test connection.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _testingSerp = true);
    try {
      final ok = await state.testSerpApiKey(key);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'SerpApi key verified! Live Google Shopping IN is ready.'
                : 'Could not verify SerpApi key. Check key or quota.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (ok) await state.saveSerpApiKey(key);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connection failed while validating SerpApi key.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _testingSerp = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!_hydrated) {
      _hydrated = true;
      _qcKeyController.text = state.quickCommerceApiKey;
      _serpKeyController.text = state.serpApiKey;
    }
    final matrix = state.quickMatrix;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.paddingOf(context).bottom + 28,
        ),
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
          // Provider 1: QuickCommerceAPI (real quick-commerce + marketplace prices & stock!)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bolt_rounded, color: AppColors.quickAccent),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Live Quick-Commerce & Store API',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: state.hasQuickCommerceKey
                              ? AppColors.primarySoft
                              : AppColors.quickSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.hasQuickCommerceKey ? 'LIVE' : 'RECOMMENDED',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: state.hasQuickCommerceKey
                                ? AppColors.primaryDark
                                : AppColors.quickAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'QuickCommerceAPI gives live ₹ prices, exact stock counts & availability across Blinkit, Zepto, Instamart, BigBasket, JioMart, Flipkart Minutes, Amazon.in, Flipkart & Croma. Free 100 credits on signup.',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => openStoreUrl(
                      context,
                      'https://quickcommerceapi.com/auth/signup',
                      'QuickCommerceAPI',
                    ),
                    child: const Text(
                      'Get free API key at quickcommerceapi.com →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _qcKeyController,
                    obscureText: _obscureQc,
                    decoration: InputDecoration(
                      labelText: 'QuickCommerceAPI Key',
                      hintText: 'Paste X-API-Key here',
                      prefixIcon: const Icon(Icons.key_rounded),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscureQc = !_obscureQc),
                        icon: Icon(
                          _obscureQc ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _testingQc ? null : () => _testQcKey(state),
                          child: _testingQc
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
                          onPressed: () => _saveQcKey(state),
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
          // Provider 2: SerpApi Google Shopping India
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
                          'Google Shopping IN (SerpApi)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: state.hasSerpApiKey
                              ? AppColors.primarySoft
                              : (isDark ? const Color(0xFF222E2B) : AppColors.lightBg),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.hasSerpApiKey ? 'LIVE' : 'OPTIONAL',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: state.hasSerpApiKey
                                ? AppColors.primaryDark
                                : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '1 credit searches ALL Indian online stores at once (Amazon.in, Flipkart, Croma, Reliance Digital, Myntra, Ajio, Tata CLiQ & more) including phones like OnePlus Nord 6.',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => openStoreUrl(
                      context,
                      'https://serpapi.com/users/sign_up',
                      'SerpApi',
                    ),
                    child: const Text(
                      'Get free API key at serpapi.com →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _serpKeyController,
                    obscureText: _obscureSerp,
                    decoration: InputDecoration(
                      labelText: 'SerpApi API Key',
                      hintText: 'Paste key from serpapi.com',
                      prefixIcon: const Icon(Icons.key_rounded),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscureSerp = !_obscureSerp),
                        icon: Icon(
                          _obscureSerp ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _testingSerp ? null : () => _testSerpKey(state),
                          child: _testingSerp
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
                          onPressed: () => _saveSerpKey(state),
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.currency_rupee_rounded, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Check Price by Udit',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.3.1 · Pure Price & Stock Comparator for India\nSupports QuickCommerceAPI + SerpApi Google Shopping (IN) across Amazon.in, Flipkart, Croma, Reliance Digital, Myntra, Ajio, Tata CLiQ, Blinkit, Zepto, Swiggy Instamart, Flipkart Minutes, BigBasket Now, JioMart Quick & Amazon Fresh.',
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
