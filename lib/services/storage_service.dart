import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/platforms_and_pincodes.dart';
import '../models/models.dart';

class StorageService {
  static const _kPinCode = 'cpbu_pin_code';
  static const _kSerpApiKey = 'cpbu_serp_api_key';
  static const _kQuickCommerceKey = 'cpbu_quick_commerce_key';
  static const _kWishlist = 'cpbu_wishlist_ids';
  static const _kAlerts = 'cpbu_price_alerts';
  static const _kRecentSearches = 'cpbu_recent_searches';
  static const _kIncludeFees = 'cpbu_include_fees';
  static const _kPreferQuick = 'cpbu_prefer_quick';
  static const _kDarkMode = 'cpbu_dark_mode';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  PinCodeInfo loadPinCode() {
    final raw = _prefs?.getString(_kPinCode);
    if (raw == null || raw.isEmpty) return IndianPinCodes.defaultPin;
    try {
      return PinCodeInfo.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return IndianPinCodes.defaultPin;
    }
  }

  Future<void> savePinCode(PinCodeInfo info) async {
    await _prefs?.setString(_kPinCode, jsonEncode(info.toJson()));
  }

  String loadSerpApiKey() => _prefs?.getString(_kSerpApiKey) ?? '';

  Future<void> saveSerpApiKey(String key) async {
    await _prefs?.setString(_kSerpApiKey, key.trim());
  }

  String loadQuickCommerceKey() => _prefs?.getString(_kQuickCommerceKey) ?? '';

  Future<void> saveQuickCommerceKey(String key) async {
    await _prefs?.setString(_kQuickCommerceKey, key.trim());
  }

  List<String> loadWishlistIds() =>
      _prefs?.getStringList(_kWishlist) ?? ['iphone-16-128', 'amul-taaza-1l'];

  Future<void> saveWishlistIds(List<String> ids) async {
    await _prefs?.setStringList(_kWishlist, ids);
  }

  List<PriceAlert> loadAlerts() {
    final raw = _prefs?.getString(_kAlerts);
    if (raw == null || raw.isEmpty) {
      return [
        PriceAlert(
          id: 'seed_alert_airpods',
          productId: 'airpods-pro-2',
          productTitle: 'Apple AirPods Pro (2nd Gen)',
          brand: 'Apple',
          targetPrice: 18500,
          currentBestPrice: 18999,
          bestPlatformName: 'Amazon.in',
          pinCode: '400001',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        PriceAlert(
          id: 'seed_alert_milk',
          productId: 'amul-taaza-1l',
          productTitle: 'Amul Taaza Toned Milk',
          brand: 'Amul',
          targetPrice: 68,
          currentBestPrice: 66,
          bestPlatformName: 'JioMart Quick',
          pinCode: '400001',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PriceAlert.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAlerts(List<PriceAlert> alerts) async {
    final encoded = jsonEncode(alerts.map((a) => a.toJson()).toList());
    await _prefs?.setString(_kAlerts, encoded);
  }

  List<String> loadRecentSearches() =>
      _prefs?.getStringList(_kRecentSearches) ??
      ['iPhone 16', 'Amul Milk 1L', 'AirPods Pro 2', 'Fortune Oil 5L'];

  Future<void> saveRecentSearches(List<String> searches) async {
    await _prefs?.setStringList(_kRecentSearches, searches);
  }

  bool loadIncludeFees() => _prefs?.getBool(_kIncludeFees) ?? true;

  Future<void> saveIncludeFees(bool value) async {
    await _prefs?.setBool(_kIncludeFees, value);
  }

  bool loadPreferQuick() => _prefs?.getBool(_kPreferQuick) ?? false;

  Future<void> savePreferQuick(bool value) async {
    await _prefs?.setBool(_kPreferQuick, value);
  }

  bool loadDarkMode() => _prefs?.getBool(_kDarkMode) ?? false;

  Future<void> saveDarkMode(bool value) async {
    await _prefs?.setBool(_kDarkMode, value);
  }
}
