import 'package:material_ui/material_ui.dart';

import '../data/platforms_and_pincodes.dart';
import '../data/sample_catalog.dart';
import '../models/models.dart';
import '../services/pincode_service.dart';
import '../services/price_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    required this.storage,
    PinCodeService? pinCodeService,
    PriceService? priceService,
  })  : _pinCodeService = pinCodeService ?? PinCodeService(),
        _priceService = priceService ?? PriceService();

  final StorageService storage;
  final PinCodeService _pinCodeService;
  final PriceService _priceService;

  late PinCodeInfo _pinCode;
  late String _serpApiKey;
  late String _quickCommerceApiKey;
  late List<String> _wishlistIds;
  late List<PriceAlert> _alerts;
  late List<String> _recentSearches;
  late bool _includeDeliveryFees;
  late bool _preferQuickDelivery;
  late bool _darkMode;
  late List<ProductDeal> _catalog;

  int _activeTab = 0;
  String _selectedCategory = 'All';
  bool _isUpdatingPin = false;
  bool _isSearching = false;
  SearchOutcome? _lastSearch;
  String _searchQuery = '';

  PinCodeInfo get pinCode => _pinCode;
  String get serpApiKey => _serpApiKey;
  String get quickCommerceApiKey => _quickCommerceApiKey;
  bool get hasSerpApiKey => _serpApiKey.trim().isNotEmpty;
  bool get hasQuickCommerceKey => _quickCommerceApiKey.trim().isNotEmpty;
  bool get hasLiveApiKey => hasSerpApiKey || hasQuickCommerceKey;
  List<String> get wishlistIds => List.unmodifiable(_wishlistIds);
  List<PriceAlert> get alerts => List.unmodifiable(_alerts);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  bool get includeDeliveryFees => _includeDeliveryFees;
  bool get preferQuickDelivery => _preferQuickDelivery;
  bool get darkMode => _darkMode;
  List<ProductDeal> get catalog => List.unmodifiable(_catalog);
  int get activeTab => _activeTab;
  String get selectedCategory => _selectedCategory;
  bool get isUpdatingPin => _isUpdatingPin;
  bool get isSearching => _isSearching;
  SearchOutcome? get lastSearch => _lastSearch;
  String get searchQuery => _searchQuery;

  List<QuickServiceability> get quickMatrix =>
      IndianPinCodes.quickMatrixForPin(_pinCode);

  int get activeQuickCount =>
      quickMatrix.where((q) => q.isServiceable).length;

  int get triggeredAlertCount =>
      _alerts.where((a) => a.isTriggered).length;

  List<ProductDeal> get filteredCatalog {
    if (_selectedCategory == 'All') return _catalog;
    return _catalog.where((p) => p.category == _selectedCategory).toList();
  }

  List<ProductDeal> get wishlistProducts {
    final result = <ProductDeal>[];
    for (final id in _wishlistIds) {
      final p = SampleCatalog.findById(id, _pinCode);
      if (p != null) result.add(p);
    }
    return result;
  }

  void hydrate() {
    _pinCode = storage.loadPinCode();
    _serpApiKey = storage.loadSerpApiKey();
    _quickCommerceApiKey = storage.loadQuickCommerceKey();
    _wishlistIds = storage.loadWishlistIds();
    _alerts = storage.loadAlerts();
    _recentSearches = storage.loadRecentSearches();
    _includeDeliveryFees = storage.loadIncludeFees();
    _preferQuickDelivery = storage.loadPreferQuick();
    _darkMode = storage.loadDarkMode();
    _rebuildCatalog();
    _refreshAlertPrices();
  }

  void _rebuildCatalog() {
    _catalog = SampleCatalog.buildCatalogForPin(_pinCode);
  }

  void _refreshAlertPrices() {
    _alerts = _alerts.map((alert) {
      final p = SampleCatalog.findById(alert.productId, _pinCode);
      final best = p?.bestOverallOffer;
      if (best != null) {
        return alert.copyWith(
          currentBestPrice: best.effectivePrice,
          bestPlatformName: best.platform.name,
          pinCode: _pinCode.pinCode,
        );
      }
      return alert;
    }).toList();
  }

  void setTab(int index) {
    if (_activeTab == index) return;
    _activeTab = index;
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Future<PinCodeInfo> updatePinCode(String rawPin) async {
    _isUpdatingPin = true;
    notifyListeners();
    try {
      final info = await _pinCodeService.lookup(rawPin);
      _pinCode = info;
      await storage.savePinCode(info);
      _rebuildCatalog();
      _refreshAlertPrices();
      await storage.saveAlerts(_alerts);
      if (_searchQuery.trim().isNotEmpty) {
        _lastSearch = await _priceService.search(
          rawInput: _searchQuery,
          pinInfo: _pinCode,
          serpApiKey: _serpApiKey,
          quickCommerceApiKey: _quickCommerceApiKey,
        );
      }
      return info;
    } finally {
      _isUpdatingPin = false;
      notifyListeners();
    }
  }

  Future<void> setPresetPinCode(PinCodeInfo info) async {
    _pinCode = info;
    await storage.savePinCode(info);
    _rebuildCatalog();
    _refreshAlertPrices();
    await storage.saveAlerts(_alerts);
    if (_searchQuery.trim().isNotEmpty) {
      _lastSearch = await _priceService.search(
        rawInput: _searchQuery,
        pinInfo: _pinCode,
        serpApiKey: _serpApiKey,
        quickCommerceApiKey: _quickCommerceApiKey,
      );
    }
    notifyListeners();
  }

  Future<SearchOutcome> runSearch(
    String rawInput, {
    bool switchToCompare = false,
  }) async {
    final trimmed = rawInput.trim();
    _searchQuery = trimmed;
    if (switchToCompare) _activeTab = 1;
    _isSearching = true;
    notifyListeners();

    try {
      final outcome = await _priceService.search(
        rawInput: trimmed,
        pinInfo: _pinCode,
        serpApiKey: _serpApiKey,
        quickCommerceApiKey: _quickCommerceApiKey,
      );
      _lastSearch = outcome;
      if (outcome.resolvedQuery.isNotEmpty) {
        _addRecentSearch(outcome.resolvedQuery);
      }
      return outcome;
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _lastSearch = null;
    notifyListeners();
  }

  void _addRecentSearch(String query) {
    final clean = query.trim();
    if (clean.isEmpty) return;
    _recentSearches.removeWhere((e) => e.toLowerCase() == clean.toLowerCase());
    _recentSearches.insert(0, clean);
    if (_recentSearches.length > 8) {
      _recentSearches = _recentSearches.sublist(0, 8);
    }
    storage.saveRecentSearches(_recentSearches);
  }

  void removeRecentSearch(String query) {
    _recentSearches.remove(query);
    storage.saveRecentSearches(_recentSearches);
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  Future<void> toggleWishlist(String productId) async {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.insert(0, productId);
    }
    await storage.saveWishlistIds(_wishlistIds);
    notifyListeners();
  }

  Future<void> addOrUpdateAlert({
    required ProductDeal product,
    required double targetPrice,
  }) async {
    final best = product.bestOverallOffer;
    final currentBest = best?.effectivePrice ?? 0;
    final platformName = best?.platform.name ?? 'Multiple stores';
    final idx = _alerts.indexWhere((a) => a.productId == product.id);
    if (idx >= 0) {
      _alerts[idx] = _alerts[idx].copyWith(
        targetPrice: targetPrice,
        currentBestPrice: currentBest,
        bestPlatformName: platformName,
        pinCode: _pinCode.pinCode,
      );
    } else {
      _alerts.insert(
        0,
        PriceAlert(
          id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
          productId: product.id,
          productTitle: product.title,
          brand: product.brand,
          targetPrice: targetPrice,
          currentBestPrice: currentBest,
          bestPlatformName: platformName,
          pinCode: _pinCode.pinCode,
          createdAt: DateTime.now(),
        ),
      );
    }
    await storage.saveAlerts(_alerts);
    notifyListeners();
  }

  Future<void> deleteAlert(String alertId) async {
    _alerts.removeWhere((a) => a.id == alertId);
    await storage.saveAlerts(_alerts);
    notifyListeners();
  }

  Future<void> saveSerpApiKey(String key) async {
    _serpApiKey = key.trim();
    await storage.saveSerpApiKey(_serpApiKey);
    notifyListeners();
  }

  Future<void> saveQuickCommerceKey(String key) async {
    _quickCommerceApiKey = key.trim();
    await storage.saveQuickCommerceKey(_quickCommerceApiKey);
    notifyListeners();
  }

  Future<bool> testSerpApiKey(String key) => _priceService.testSerpApiKey(key);

  Future<(bool, String)> testQuickCommerceKey(String key) =>
      _priceService.testQuickCommerceKey(key, _pinCode);

  Future<void> setIncludeDeliveryFees(bool value) async {
    _includeDeliveryFees = value;
    await storage.saveIncludeFees(value);
    notifyListeners();
  }

  Future<void> setPreferQuickDelivery(bool value) async {
    _preferQuickDelivery = value;
    await storage.savePreferQuick(value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await storage.saveDarkMode(value);
    notifyListeners();
  }

  ProductDeal? findProductById(String id) {
    return SampleCatalog.findById(id, _pinCode);
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
