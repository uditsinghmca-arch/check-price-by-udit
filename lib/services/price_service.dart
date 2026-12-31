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
    this.needsApiSetup = false,
  });

  final List<ProductDeal> products;
  final String resolvedQuery;
  final bool isLive;
  final bool extractedFromUrl;
  final String? sourceDomain;
  final String? notice;
  final bool needsApiSetup;
}

class PriceService {
  PriceService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Checks if the user pasted a shopping URL and extracts a clean product query.
  (String query, String? domain, bool isUrl) parseInput(String rawInput) {
    final trimmed = rawInput.trim();
    final urlMatch =
        RegExp(r'https?://[^\s]+', caseSensitive: false).firstMatch(trimmed);
    if (urlMatch == null) {
      return (trimmed, null, false);
    }

    final urlStr = urlMatch.group(0)!;
    final uri = Uri.tryParse(urlStr);
    if (uri == null) return (trimmed, null, false);

    final domain = uri.host.replaceFirst(RegExp(r'^www\.'), '');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    String candidate = '';

    final markerIndex = segments.indexWhere(
      (s) =>
          const ['dp', 'p', 'gp', 'prid', 'pvid', 'buy'].contains(s.toLowerCase()),
    );
    if (markerIndex > 0) {
      candidate = segments[markerIndex - 1];
    } else if (segments.isNotEmpty) {
      final filtered = segments.where(
        (s) =>
            !const ['prn', 'pn', 'product', 'item', 's', 'search']
                .contains(s.toLowerCase()) &&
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

    final withoutUrl = trimmed.replaceAll(urlStr, '').trim();
    return (withoutUrl.isNotEmpty ? withoutUrl : domain, domain, true);
  }

  /// Searches across Indian platforms using live QuickCommerceAPI and/or
  /// SerpApi Google Shopping when API keys are configured. Merges both
  /// providers when both keys are present. Otherwise falls back honestly to
  /// sample catalog items or PIN-aware platform availability + store links.
  Future<SearchOutcome> search({
    required String rawInput,
    required PinCodeInfo pinInfo,
    required String serpApiKey,
    String quickCommerceApiKey = '',
  }) async {
    final (query, domain, isUrl) = parseInput(rawInput);
    if (query.isEmpty) {
      return SearchOutcome(
        products: SampleCatalog.buildCatalogForPin(pinInfo),
        resolvedQuery: '',
        isLive: false,
      );
    }

    final qcKey = quickCommerceApiKey.trim();
    final spKey = serpApiKey.trim();
    final errors = <String>[];
    final liveOffers = <PlatformOffer>[];
    String? bestTitle;
    String? thumbnail;
    final usedSources = <String>[];

    // Fetch live offers in parallel from whichever API keys are configured.
    final tasks = <Future<void>>[];

    if (qcKey.isNotEmpty) {
      tasks.add(() async {
        try {
          final res = await _fetchFromQuickCommerceApi(
            query: query,
            pinInfo: pinInfo,
            apiKey: qcKey,
          );
          if (res.$1.isNotEmpty) {
            liveOffers.addAll(res.$1);
            bestTitle ??= res.$2;
            thumbnail ??= res.$3;
            usedSources.add('QuickCommerceAPI');
          }
        } catch (e) {
          errors.add('QuickCommerce: ${_shortError(e)}');
        }
      }());
    }

    if (spKey.isNotEmpty) {
      tasks.add(() async {
        try {
          final res = await _fetchFromSerpApi(
            query: query,
            pinInfo: pinInfo,
            apiKey: spKey,
          );
          if (res.$1.isNotEmpty) {
            liveOffers.addAll(res.$1);
            bestTitle ??= res.$2;
            thumbnail ??= res.$3;
            usedSources.add('Google Shopping IN');
          }
        } catch (e) {
          errors.add('SerpApi: ${_shortError(e)}');
        }
      }());
    }

    if (tasks.isNotEmpty) {
      await Future.wait(tasks);
    }

    if (liveOffers.isNotEmpty) {
      // Keep the cheapest live offer per platform (preferring in-stock over out-of-stock).
      final bestByPlatform = <String, PlatformOffer>{};
      for (final offer in liveOffers) {
        final existing = bestByPlatform[offer.platform.id];
        if (existing == null) {
          bestByPlatform[offer.platform.id] = offer;
        } else if (offer.inStock && !existing.inStock) {
          bestByPlatform[offer.platform.id] = offer;
        } else if (offer.inStock == existing.inStock &&
            offer.effectivePrice < existing.effectivePrice) {
          bestByPlatform[offer.platform.id] = offer;
        }
      }

      final merged = bestByPlatform.values.toList()
        ..sort((a, b) {
          if (a.isAvailable != b.isAvailable) return a.isAvailable ? -1 : 1;
          return a.effectivePrice.compareTo(b.effectivePrice);
        });

      final inStockOffers = merged.where((o) => o.isAvailable).toList();
      final baseline = inStockOffers.isNotEmpty
          ? inStockOffers.first.price
          : merged.first.price;
      final history = List<double>.generate(
        12,
        (i) => double.parse(
          (baseline * (1.06 - (i * 0.005) + ((i.isEven ? 1 : -1) * 0.01)))
              .toStringAsFixed(0),
        ),
      );

      final liveDeal = ProductDeal(
        id: 'live_${query.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
        title: (bestTitle != null && bestTitle!.trim().isNotEmpty)
            ? bestTitle!.trim()
            : query,
        brand: usedSources.join(' + '),
        category: 'Live Prices',
        unitOrVariant: 'PIN ${pinInfo.pinCode} · ${merged.length} live platforms',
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

      final catalogExtras = SampleCatalog.search(query, pinInfo)
          .where((p) => p.title.toLowerCase() != liveDeal.title.toLowerCase())
          .take(2)
          .toList();

      return SearchOutcome(
        products: [liveDeal, ...catalogExtras],
        resolvedQuery: query,
        isLive: true,
        extractedFromUrl: isUrl,
        sourceDomain: domain,
        notice:
            'Live prices & stock via ${usedSources.join(" + ")} for PIN ${pinInfo.pinCode}.',
      );
    }

    final fallback = _buildFallbackResults(query, pinInfo);
    final exactCatalogHit = SampleCatalog.search(query, pinInfo).isNotEmpty;
    final hasAnyKey = qcKey.isNotEmpty || spKey.isNotEmpty;

    String notice;
    if (errors.isNotEmpty) {
      notice = 'Live API error (${errors.join("; ")}). Check your key in Settings.';
    } else if (hasAnyKey) {
      notice =
          'No live offers matched "$query" at PIN ${pinInfo.pinCode}. Try adding the brand name (e.g., "OnePlus $query").';
    } else if (exactCatalogHit) {
      notice =
          'Demo catalog prices + PIN ${pinInfo.pinCode} quick-delivery ETAs. Connect QuickCommerceAPI or SerpApi in Settings for live prices & stock on any product.';
    } else {
      notice =
          'Connect a free QuickCommerceAPI (100 credits) or SerpApi key in Settings to load real ₹ prices & stock availability for "$query".';
    }

    return SearchOutcome(
      products: fallback,
      resolvedQuery: query,
      isLive: false,
      extractedFromUrl: isUrl,
      sourceDomain: domain,
      notice: notice,
      needsApiSetup: !hasAnyKey && !exactCatalogHit,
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

  /// Strips accidental whitespace, newlines, quotes, or header prefixes when
  /// a user pastes an API key from a dashboard or cURL snippet.
  String sanitizeApiKey(String raw) {
    var k = raw.trim();
    k = k.replaceAll(RegExp(r'^(x-api-key|authorization)\s*:\s*', caseSensitive: false), '');
    k = k.replaceAll(RegExp(r'^bearer\s+', caseSensitive: false), '');
    k = k.replaceAll(RegExp(r'^api_key\s*=\s*', caseSensitive: false), '');
    k = k.replaceAll(RegExp(r'''^["']|["']$'''), '');
    k = k.replaceAll(RegExp(r'\s+'), '');
    return k;
  }

  Future<(bool, String)> testQuickCommerceKey(
    String apiKey,
    PinCodeInfo pinInfo,
  ) async {
    final key = sanitizeApiKey(apiKey);
    if (key.isEmpty) return (false, 'Key is empty');
    final uri = Uri.https('api.quickcommerceapi.com', '/v1/credits');
    final res = await _client.get(
      uri,
      headers: {'X-API-Key': key, 'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 10));

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final summary = body['summary'] as Map<String, dynamic>?;
      final rem = summary?['total_available'] ?? body['credits_remaining'];
      return (
        true,
        rem != null
            ? 'Verified! $rem credits available (0 credits used).'
            : 'QuickCommerceAPI key verified!',
      );
    }

    String detail = '';
    try {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      detail = (body['detail'] ?? body['message'] ?? body['error'] ?? '').toString().trim();
    } catch (_) {}

    if (res.statusCode == 401) {
      final hint = detail.isNotEmpty ? ' ($detail)' : '';
      return (
        false,
        'HTTP 401: Invalid QuickCommerceAPI key$hint. Copy only the key from quickcommerceapi.com Dashboard (not SerpApi).',
      );
    }
    return (
      false,
      'HTTP ${res.statusCode}${detail.isNotEmpty ? ": $detail" : ": Check API key or credits."}',
    );
  }

  List<StorePlatform> _selectQuickCommercePlatforms(String query) {
    final q = query.toLowerCase();
    final isGrocery = const [
      'milk', 'oil', 'tea', 'coffee', 'atta', 'rice', 'dal', 'sugar', 'bread',
      'egg', 'butter', 'paneer', 'curd', 'chocolate', 'maggi', 'noodle',
      'biscuit', 'soap', 'shampoo', 'chips', 'juice', 'water', 'snack', 'fruit',
      'vegetable', 'onion', 'potato', 'tomato',
    ].any(q.contains);

    if (isGrocery) {
      return const [
        StorePlatforms.blinkit,
        StorePlatforms.zepto,
        StorePlatforms.instamart,
        StorePlatforms.bbnow,
        StorePlatforms.jiomartQuick,
      ];
    }

    // Note: Croma & RelianceDigital are item-only on QuickCommerceAPI (/v1/item),
    // not /v1/search — use searchable marketplaces + quick-commerce apps here.
    return const [
      StorePlatforms.amazon,
      StorePlatforms.flipkart,
      StorePlatforms.blinkit,
      StorePlatforms.zepto,
      StorePlatforms.flipkartMinutes,
    ];
  }

  Future<(List<PlatformOffer>, String?, String?)> _fetchFromQuickCommerceApi({
    required String query,
    required PinCodeInfo pinInfo,
    required String apiKey,
  }) async {
    final cleanKey = sanitizeApiKey(apiKey);
    final coords = IndianPinCodes.coordsForPin(pinInfo);
    final targets = _selectQuickCommercePlatforms(query);
    final offers = <PlatformOffer>[];
    String? bestTitle;
    String? thumbnail;

    final futures = targets.map((platform) async {
      final apiPlatform = platform.quickCommerceApiName;
      if (apiPlatform == null) return;
      final uri = Uri.https('api.quickcommerceapi.com', '/v1/search', {
        'q': query,
        'lat': coords.$1.toString(),
        'lon': coords.$2.toString(),
        'pincode': pinInfo.pinCode,
        'platform': apiPlatform,
      });

      final res = await _client.get(
        uri,
        headers: {'X-API-Key': cleanKey, 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 12));

      if (res.statusCode != 200) {
        if (res.statusCode == 401 || res.statusCode == 403) {
          throw Exception('Invalid API key (HTTP ${res.statusCode})');
        }
        return;
      }

      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>?;
      final products = (data?['products'] as List<dynamic>?) ?? const [];
      if (products.isEmpty) return;

      final first = products.first as Map<String, dynamic>;
      final price = _parsePrice(first['offer_price'] ?? first['price']);
      if (price == null || price <= 0) return;
      final mrp = _parsePrice(first['mrp']) ?? price;
      final name = (first['name'] as String? ?? query).trim();
      final available = first['available'] as bool? ?? true;
      final inventory = (first['inventory'] as num?)?.toInt();
      final rating = (first['rating'] as num?)?.toDouble() ?? 4.3;
      final images = first['images'] as List<dynamic>?;
      final imageUrl = (images != null && images.isNotEmpty)
          ? images.first?.toString()
          : null;
      final deeplink = (first['deeplink'] ?? first['url'] ?? '') as String;
      final platformMeta = first['platform'] as Map<String, dynamic>?;
      final apiSla = (platformMeta?['sla'] ?? first['eta'] ?? data?['eta'])
          ?.toString()
          .trim();

      bestTitle ??= name;
      thumbnail ??= imageUrl;

      if (platform.isQuick) {
        final svc = IndianPinCodes.evaluateQuickServiceability(
          platform: platform,
          pinInfo: pinInfo,
          orderValue: price,
        );
        offers.add(
          PlatformOffer(
            platform: platform,
            price: price,
            mrp: mrp < price ? price : mrp,
            deliveryFee: svc.deliveryFee.toDouble(),
            handlingFee: svc.handlingFee.toDouble(),
            etaLabel: (apiSla != null && apiSla.isNotEmpty)
                ? apiSla
                : (svc.isServiceable ? svc.etaLabel : 'Unavailable'),
            etaMinutes: svc.etaMinutes,
            url: deeplink.isNotEmpty
                ? deeplink
                : platform.buildSearchUrl(query, pinCode: pinInfo.pinCode),
            inStock: available,
            isServiceableAtPin: available || svc.isServiceable,
            rating: rating,
            reviewCount: (first['rating_count'] as num?)?.toInt() ?? 0,
            offerNote: first['quantity']?.toString(),
            distanceKm: svc.isServiceable ? svc.distanceKm : null,
            isLivePrice: true,
            inventoryCount: inventory,
            explicitStockKnown: true,
          ),
        );
      } else {
        final freeShip = platform.freeDeliveryThreshold == 0 ||
            price >= platform.freeDeliveryThreshold;
        offers.add(
          PlatformOffer(
            platform: platform,
            price: price,
            mrp: mrp < price ? price : mrp,
            deliveryFee: freeShip ? 0.0 : platform.baseDeliveryFee.toDouble(),
            handlingFee: 0,
            etaLabel: pinInfo.zoneTier == ZoneTier.tier3 ? '3–5 days' : '1–3 days',
            etaMinutes: 2 * 24 * 60,
            url: deeplink.isNotEmpty
                ? deeplink
                : platform.buildSearchUrl(query, pinCode: pinInfo.pinCode),
            inStock: available,
            isServiceableAtPin: true,
            rating: rating,
            reviewCount: (first['rating_count'] as num?)?.toInt() ?? 0,
            offerNote: first['brand']?.toString(),
            isLivePrice: true,
            inventoryCount: inventory,
            explicitStockKnown: true,
          ),
        );
      }
    });

    await Future.wait(futures);
    return (offers, bestTitle, thumbnail);
  }

  Future<(List<PlatformOffer>, String?, String?)> _fetchFromSerpApi({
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
    if (rawList.isEmpty) return (<PlatformOffer>[], null, null);

    final offers = <PlatformOffer>[];
    String? thumbnail;
    String? bestTitle;

    for (final item in rawList) {
      final map = item as Map<String, dynamic>;
      final extractedPrice = _parsePrice(map['extracted_price'] ?? map['price']);
      if (extractedPrice == null || extractedPrice <= 0) continue;

      final sourceName = (map['source'] as String? ?? 'Online Store').trim();
      final platform = StorePlatforms.matchMerchant(sourceName);
      final title = (map['title'] as String? ?? query).trim();
      bestTitle ??= title;
      thumbnail ??= map['thumbnail'] as String?;
      final mrp = _parsePrice(map['extracted_old_price'] ?? map['old_price']) ??
          extractedPrice;
      final link = (map['product_link'] ?? map['link'] ?? '') as String;
      final rating = (map['rating'] as num?)?.toDouble() ?? 4.3;
      final reviews = (map['reviews'] as num?)?.toInt() ?? 0;
      final deliveryText = (map['delivery'] as String? ?? '').trim();
      final extensions = (map['extensions'] as List<dynamic>?)
              ?.map((e) => e.toString().toLowerCase())
              .join(' ') ??
          '';
      final isOutOfStock = deliveryText.toLowerCase().contains('out of stock') ||
          extensions.contains('out of stock');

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
            inStock: !isOutOfStock,
            isServiceableAtPin: svc.isServiceable,
            rating: rating,
            reviewCount: reviews,
            offerNote:
                svc.surgeNote ?? (deliveryText.isNotEmpty ? deliveryText : null),
            unavailabilityReason: svc.reason,
            distanceKm: svc.isServiceable ? svc.distanceKm : null,
            isLivePrice: true,
            explicitStockKnown: true,
          ),
        );
      } else {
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
            inStock: !isOutOfStock,
            isServiceableAtPin: true,
            rating: rating,
            reviewCount: reviews,
            isLivePrice: true,
            explicitStockKnown: true,
          ),
        );
      }
    }

    return (offers, bestTitle, thumbnail);
  }

  List<ProductDeal> _buildFallbackResults(String query, PinCodeInfo pinInfo) {
    final matches = SampleCatalog.search(query, pinInfo);
    if (matches.isNotEmpty) return matches;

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
                ? 'Quick hub active · Connect live API for exact price'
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
            etaLabel:
                pinInfo.zoneTier == ZoneTier.tier3 ? '3–5 days' : '1–3 days',
            etaMinutes: 2 * 24 * 60,
            url: platform.buildSearchUrl(title, pinCode: pinInfo.pinCode),
            inStock: true,
            isServiceableAtPin: true,
            rating: 0,
            reviewCount: 0,
            offerNote: 'Connect live API for exact ₹ price & stock',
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
        unitOrVariant: 'PIN ${pinInfo.pinCode} · Live API needed for ₹ prices',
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
    if (q.contains('phone') ||
        q.contains('iphone') ||
        q.contains('pixel') ||
        q.contains('oneplus') ||
        q.contains('nord') ||
        q.contains('samsung') ||
        q.contains('redmi') ||
        q.contains('realme')) {
      return 'phone';
    }
    if (q.contains('laptop') ||
        q.contains('macbook') ||
        q.contains('notebook')) {
      return 'laptop';
    }
    if (q.contains('watch') || q.contains('smartwatch')) return 'watch';
    if (q.contains('tv') || q.contains('monitor')) return 'tv';
    if (q.contains('headphone') || q.contains('xm5')) return 'headphones';
    if (q.contains('bud') || q.contains('airpod') || q.contains('earphone')) {
      return 'earbuds';
    }
    if (q.contains('milk') ||
        q.contains('curd') ||
        q.contains('paneer') ||
        q.contains('water')) {
      return 'milk';
    }
    if (q.contains('oil') || q.contains('ghee')) return 'oil';
    if (q.contains('tea') || q.contains('coffee') || q.contains('chai')) {
      return 'tea';
    }
    if (q.contains('chocolate') ||
        q.contains('biscuit') ||
        q.contains('snack')) {
      return 'chocolate';
    }
    if (q.contains('shoe') || q.contains('sneaker') || q.contains('nike')) {
      return 'shoe';
    }
    if (q.contains('serum') ||
        q.contains('cream') ||
        q.contains('face') ||
        q.contains('shampoo')) {
      return 'serum';
    }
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
