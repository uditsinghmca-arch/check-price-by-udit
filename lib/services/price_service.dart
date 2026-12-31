import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../data/platforms_and_pincodes.dart';
import '../data/sample_catalog.dart';
import '../models/models.dart';

class SearchOutcome {
  const SearchOutcome({
    required this.products,
    required this.resolvedQuery,
    required this.isLive,
    this.extractedFromUrl = false,
    this.sourceDomain,
    this.notice,
  });

  final List<ProductDeal> products;
  final String resolvedQuery;
  final bool isLive;
  final bool extractedFromUrl;
  final String? sourceDomain;
  final String? notice;
}

class PriceService {
  PriceService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Checks if the user pasted a shopping URL and extracts a clean product query.
  (String query, String? domain, bool isUrl) parseInput(String rawInput) {
    final trimmed = rawInput.trim();
    final urlMatch = RegExp(r'https?://[^\s]+', caseSensitive: false).firstMatch(trimmed);
    if (urlMatch == null) {
      return (trimmed, null, false);
    }

    final urlStr = urlMatch.group(0)!;
    final uri = Uri.tryParse(urlStr);
    if (uri == null) return (trimmed, null, false);

    final domain = uri.host.replaceFirst(RegExp(r'^www\.'), '');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    String candidate = '';

    // Common Indian e-commerce URL slug patterns:
    // amazon.in/Apple-iPhone-16-128-GB/dp/B0...
    // flipkart.com/apple-iphone-16/p/itm...
    // blinkit.com/prn/amul-taaza-milk/prid/123
    // zeptonow.com/pn/amul-taaza/pvid/...
    final markerIndex = segments.indexWhere(
      (s) => const ['dp', 'p', 'gp', 'prid', 'pvid', 'buy'].contains(s.toLowerCase()),
    );
    if (markerIndex > 0) {
      candidate = segments[markerIndex - 1];
    } else if (segments.isNotEmpty) {
      final filtered = segments.where(
        (s) => !const ['prn', 'pn', 'product', 'item', 's', 'search'].contains(s.toLowerCase()) &&
            !RegExp(r'^[0-9]+$').hasMatch(s),
      );
      if (filtered.isNotEmpty) {
        candidate = filtered.reduce((a, b) => a.length >= b.length ? a : b);
      }
    }

    if (candidate.isEmpty) {
      candidate = uri.queryParameters['k'] ??
          uri.queryParameters['q'] ??
          uri.queryParameters['query'] ??
          uri.queryParameters['text'] ??
          '';
    }

    final cleaned = Uri.decodeComponent(candidate)
        .replaceAll(RegExp(r'[-_+]+'), ' ')
        .replaceAll(RegExp(r'\.(html|htm)$', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.length >= 2) {
      return (cleaned, domain, true);
    }

    // If user shared text alongside the URL ("Check out this product https://...")
    final withoutUrl = trimmed.replaceAll(urlStr, '').trim();
    return (withoutUrl.isNotEmpty ? withoutUrl : domain, domain, true);
  }

  /// Searches across Indian platforms using live SerpApi Google Shopping when an
  /// API key is configured, otherwise falls back to our smart catalog + direct
  /// search launcher across all 14 standard & quick-commerce stores.
  Future<SearchOutcome> search({
    required String rawInput,
    required PinCodeInfo pinInfo,
    required String serpApiKey,
  }) async {
    final (query, domain, isUrl) = parseInput(rawInput);
    if (query.isEmpty) {
      return SearchOutcome(
        products: SampleCatalog.buildCatalogForPin(pinInfo),
        resolvedQuery: '',
        isLive: false,
      );
    }

    final trimmedKey = serpApiKey.trim();
    if (trimmedKey.isNotEmpty) {
      try {
        final liveProduct = await _fetchFromSerpApi(
          query: query,
          pinInfo: pinInfo,
          apiKey: trimmedKey,
        );
        if (liveProduct != null) {
          final catalogExtras = SampleCatalog.search(query, pinInfo)
              .where((p) => p.title.toLowerCase() != liveProduct.title.toLowerCase())
              .take(3)
              .toList();
          return SearchOutcome(
            products: [liveProduct, ...catalogExtras],
            resolvedQuery: query,
            isLive: true,
            extractedFromUrl: isUrl,
            sourceDomain: domain,
            notice: 'Live Google Shopping prices (India) + quick-delivery check for ${pinInfo.pinCode}',
          );
        }
      } catch (e) {
        final fallback = _buildFallbackResults(query, pinInfo);
        return SearchOutcome(
          products: fallback,
          resolvedQuery: query,
          isLive: false,
          extractedFromUrl: isUrl,
          sourceDomain: domain,
          notice: 'Live API unavailable (${_shortError(e)}). Showing catalog & live store links.',
        );
      }
    }

    final fallback = _buildFallbackResults(query, pinInfo);
    final exactCatalogHit = SampleCatalog.search(query, pinInfo).isNotEmpty;
    return SearchOutcome(
      products: fallback,
      resolvedQuery: query,
      isLive: false,
      extractedFromUrl: isUrl,
      sourceDomain: domain,
      notice: exactCatalogHit
          ? 'Demo catalog prices + PIN ${pinInfo.pinCode} quick-delivery ETAs. Add SerpApi key in Settings for live web prices.'
          : 'No exact sample entry for "$query". Tap any store below to check live prices & quick-delivery availability.',
    );
  }

  Future<bool> testSerpApiKey(String apiKey) async {
    final key = apiKey.trim();
    if (key.isEmpty) return false;
    final uri = Uri.https('serpapi.com', '/account.json', {'api_key': key});
    final res = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return false;
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['error'] == null;
  }

  Future<ProductDeal?> _fetchFromSerpApi({
    required String query,
    required PinCodeInfo pinInfo,
    required String apiKey,
  }) async {
    final uri = Uri.https('serpapi.com', '/search.json', {
      'engine': 'google_shopping',
      'q': query,
      'gl': 'in',
      'hl': 'en',
      'location': '${pinInfo.city}, ${pinInfo.state}, India',
      'num': '20',
      'api_key': apiKey,
    });

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['error'] != null) {
      throw Exception(data['error'].toString());
    }

    final rawList = data['shopping_results'] as List<dynamic>? ?? [];
    if (rawList.isEmpty) return null;

    final offers = <PlatformOffer>[];
    String? thumbnail;
    String bestTitle = query;

    for (final item in rawList) {
      final map = item as Map<String, dynamic>;
      final extractedPrice = _parsePrice(map['extracted_price'] ?? map['price']);
      if (extractedPrice == null || extractedPrice <= 0) continue;

      final sourceName = (map['source'] as String? ?? 'Online Store').trim();
      final platform = StorePlatforms.matchMerchant(sourceName);
      final title = (map['title'] as String? ?? query).trim();
      if (offers.isEmpty) {
        bestTitle = title;
        thumbnail = map['thumbnail'] as String?;
      }
      final mrp = _parsePrice(map['extracted_old_price'] ?? map['old_price']) ??
          extractedPrice;
      final link = (map['product_link'] ?? map['link'] ?? '') as String;
      final rating = (map['rating'] as num?)?.toDouble() ?? 4.3;
      final reviews = (map['reviews'] as num?)?.toInt() ?? 0;

      if (platform.isQuick) {
        final svc = IndianPinCodes.evaluateQuickServiceability(
          platform: platform,
          pinInfo: pinInfo,
          orderValue: extractedPrice,
        );
        offers.add(
          PlatformOffer(
            platform: platform,
            price: extractedPrice,
            mrp: mrp < extractedPrice ? extractedPrice : mrp,
            deliveryFee: svc.deliveryFee.toDouble(),
            handlingFee: svc.handlingFee.toDouble(),
            etaLabel: svc.isServiceable ? svc.etaLabel : 'Unavailable',
            etaMinutes: svc.etaMinutes,
            url: link.isNotEmpty
                ? link
                : platform.buildSearchUrl(query, pinCode: pinInfo.pinCode),
            inStock: true,
            isServiceableAtPin: svc.isServiceable,
            rating: rating,
            reviewCount: reviews,
            offerNote: svc.surgeNote ?? map['delivery'] as String?,
            unavailabilityReason: svc.reason,
            distanceKm: svc.isServiceable ? svc.distanceKm : null,
            isLivePrice: true,
          ),
        );
      } else {
        final deliveryText = (map['delivery'] as String? ?? '').trim();
        final isFree = deliveryText.toLowerCase().contains('free') ||
            platform.freeDeliveryThreshold == 0 ||
            extractedPrice >= platform.freeDeliveryThreshold;
        final fee = isFree ? 0.0 : platform.baseDeliveryFee.toDouble();
        offers.add(
          PlatformOffer(
            platform: platform,
            price: extractedPrice,
            mrp: mrp < extractedPrice ? extractedPrice : mrp,
            deliveryFee: fee,
            handlingFee: 0,
            etaLabel: deliveryText.isNotEmpty ? deliveryText : '2–4 days',
            etaMinutes: 2 * 24 * 60,
            url: link.isNotEmpty
                ? link
                : platform.buildSearchUrl(query, pinCode: pinInfo.pinCode),
            inStock: true,
            isServiceableAtPin: true,
            rating: rating,
            reviewCount: reviews,
            isLivePrice: true,
          ),
        );
      }
    }

    if (offers.isEmpty) return null;

    // Deduplicate keeping cheapest per platform
    final cheapestByPlatform = <String, PlatformOffer>{};
    for (final offer in offers) {
      final existing = cheapestByPlatform[offer.platform.id];
      if (existing == null || offer.effectivePrice < existing.effectivePrice) {
        cheapestByPlatform[offer.platform.id] = offer;
      }
    }

    final merged = cheapestByPlatform.values.toList();
    merged.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
    final baseline = merged.first.price;
    final history = List<double>.generate(
      12,
      (i) => double.parse(
        (baseline * (1.06 - (i * 0.005) + ((i.isEven ? 1 : -1) * 0.01)))
            .toStringAsFixed(0),
      ),
    );

    return ProductDeal(
      id: 'live_${query.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
      title: bestTitle,
      brand: 'Live Search',
      category: 'Web Results',
      unitOrVariant: 'PIN ${pinInfo.pinCode} · ${merged.length} platforms',
      iconName: _guessIcon(query),
      accentColor: const Color(0xFF0A7E64),
      rating: merged.first.rating,
      reviewCount: merged.first.reviewCount,
      priceHistory30d: history,
      offers: merged,
      dataSource: DataSourceKind.liveApi,
      pinCode: pinInfo.pinCode,
      imageUrl: thumbnail,
    );
  }

  List<ProductDeal> _buildFallbackResults(String query, PinCodeInfo pinInfo) {
    final matches = SampleCatalog.search(query, pinInfo);
    if (matches.isNotEmpty) return matches;

    // Create a smart cross-platform launcher deal for ANY arbitrary product query
    final title = query
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + (w.length > 1 ? w.substring(1) : ''))
        .join(' ');

    final offers = <PlatformOffer>[];
    for (final platform in StorePlatforms.all) {
      if (platform.isQuick) {
        final svc = IndianPinCodes.evaluateQuickServiceability(
          platform: platform,
          pinInfo: pinInfo,
          orderValue: 0,
        );
        offers.add(
          PlatformOffer(
            platform: platform,
            price: 0,
            mrp: 0,
            deliveryFee: svc.deliveryFee.toDouble(),
            handlingFee: svc.handlingFee.toDouble(),
            etaLabel: svc.isServiceable ? svc.etaLabel : 'Unavailable',
            etaMinutes: svc.etaMinutes,
            url: platform.buildSearchUrl(title, pinCode: pinInfo.pinCode),
            inStock: true,
            isServiceableAtPin: svc.isServiceable,
            rating: 0,
            reviewCount: 0,
            offerNote: svc.isServiceable
                ? 'Tap to check live price at ${pinInfo.pinCode}'
                : null,
            unavailabilityReason: svc.reason,
            distanceKm: svc.isServiceable ? svc.distanceKm : null,
          ),
        );
      } else {
        offers.add(
          PlatformOffer(
            platform: platform,
            price: 0,
            mrp: 0,
            deliveryFee: 0,
            handlingFee: 0,
            etaLabel: pinInfo.zoneTier == ZoneTier.tier3 ? '3–5 days' : '1–3 days',
            etaMinutes: 2 * 24 * 60,
            url: platform.buildSearchUrl(title, pinCode: pinInfo.pinCode),
            inStock: true,
            isServiceableAtPin: true,
            rating: 0,
            reviewCount: 0,
            offerNote: 'Open live search on ${platform.domain}',
          ),
        );
      }
    }

    return [
      ProductDeal(
        id: 'direct_${query.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
        title: title,
        brand: 'Multi-Store Search',
        category: 'All Platforms',
        unitOrVariant: 'Direct search across 14 Indian stores',
        iconName: _guessIcon(query),
        accentColor: const Color(0xFF0A7E64),
        rating: 0,
        reviewCount: 0,
        priceHistory30d: const [],
        offers: offers,
        dataSource: DataSourceKind.directSearchOnly,
        pinCode: pinInfo.pinCode,
      ),
    ];
  }

  double? _parsePrice(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    final str = raw.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(str);
  }

  String _guessIcon(String query) {
    final q = query.toLowerCase();
    if (q.contains('phone') || q.contains('iphone') || q.contains('pixel') || q.contains('oneplus') || q.contains('samsung')) {
      return 'phone';
    }
    if (q.contains('laptop') || q.contains('macbook') || q.contains('notebook')) return 'laptop';
    if (q.contains('watch') || q.contains('smartwatch')) return 'watch';
    if (q.contains('tv') || q.contains('monitor')) return 'tv';
    if (q.contains('headphone') || q.contains('xm5')) return 'headphones';
    if (q.contains('bud') || q.contains('airpod') || q.contains('earphone')) return 'earbuds';
    if (q.contains('milk') || q.contains('curd') || q.contains('paneer') || q.contains('water')) return 'milk';
    if (q.contains('oil') || q.contains('ghee')) return 'oil';
    if (q.contains('tea') || q.contains('coffee') || q.contains('chai')) return 'tea';
    if (q.contains('chocolate') || q.contains('biscuit') || q.contains('snack')) return 'chocolate';
    if (q.contains('shoe') || q.contains('sneaker') || q.contains('nike')) return 'shoe';
    if (q.contains('serum') || q.contains('cream') || q.contains('face') || q.contains('shampoo')) return 'serum';
    if (q.contains('vacuum') || q.contains('dyson')) return 'vacuum';
    if (q.contains('mouse') || q.contains('keyboard')) return 'mouse';
    if (q.contains('camera')) return 'camera';
    return 'bag';
  }

  String _shortError(Object e) {
    final s = e.toString().replaceFirst('Exception: ', '');
    return s.length > 48 ? '${s.substring(0, 48)}...' : s;
  }
}
