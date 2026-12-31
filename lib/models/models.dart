import 'package:material_ui/material_ui.dart';

enum PlatformType {
  quickDelivery,
  standard,
}

enum ZoneTier {
  metro,
  tier2,
  tier3,
}

enum DealFilterMode {
  all,
  quickOnly,
  standardOnly,
  inStockOnly,
}

enum DealSortMode {
  lowestTotal,
  fastestDelivery,
  lowestListed,
  highestRating,
}

enum DataSourceKind {
  liveApi,
  smartCatalog,
  directSearchOnly,
}

class StorePlatform {
  const StorePlatform({
    required this.id,
    required this.name,
    required this.shortName,
    required this.initials,
    required this.type,
    required this.brandColor,
    required this.accentTextColor,
    required this.tagline,
    required this.domain,
    required this.searchUrlTemplate,
    this.freeDeliveryThreshold = 0,
    this.baseDeliveryFee = 0,
    this.handlingFee = 0,
    this.supportsTier2 = true,
    this.supportsTier3 = false,
    this.quickCommerceApiName,
  });

  final String id;
  final String name;
  final String shortName;
  final String initials;
  final PlatformType type;
  final Color brandColor;
  final Color accentTextColor;
  final String tagline;
  final String domain;
  final String searchUrlTemplate;
  final int freeDeliveryThreshold;
  final int baseDeliveryFee;
  final int handlingFee;
  final bool supportsTier2;
  final bool supportsTier3;
  final String? quickCommerceApiName;

  bool get isQuick => type == PlatformType.quickDelivery;

  String buildSearchUrl(String query, {String? pinCode}) {
    final encoded = Uri.encodeQueryComponent(query.trim());
    var url = searchUrlTemplate.replaceAll('{query}', encoded);
    if (pinCode != null && pinCode.isNotEmpty) {
      url = url.replaceAll('{pin}', pinCode);
    }
    return url;
  }
}

class PinCodeInfo {
  const PinCodeInfo({
    required this.pinCode,
    required this.area,
    required this.city,
    required this.state,
    required this.zoneTier,
    this.fromLiveApi = false,
    this.lat,
    this.lon,
  });

  final String pinCode;
  final String area;
  final String city;
  final String state;
  final ZoneTier zoneTier;
  final bool fromLiveApi;
  final double? lat;
  final double? lon;

  String get shortLabel => '$pinCode · $city';

  String get fullLabel => area.isNotEmpty && area != city
      ? '$area, $city ($pinCode)'
      : '$city, $state ($pinCode)';

  String get tierBadge => switch (zoneTier) {
        ZoneTier.metro => 'Metro Express Hub',
        ZoneTier.tier2 => 'Tier-2 Fast Hub',
        ZoneTier.tier3 => 'Standard Network',
      };

  Map<String, dynamic> toJson() => {
        'pinCode': pinCode,
        'area': area,
        'city': city,
        'state': state,
        'zoneTier': zoneTier.name,
        'fromLiveApi': fromLiveApi,
        if (lat != null) 'lat': lat,
        if (lon != null) 'lon': lon,
      };

  factory PinCodeInfo.fromJson(Map<String, dynamic> json) {
    final tierStr = json['zoneTier'] as String? ?? 'metro';
    final tier = ZoneTier.values.firstWhere(
      (e) => e.name == tierStr,
      orElse: () => ZoneTier.metro,
    );
    return PinCodeInfo(
      pinCode: json['pinCode'] as String? ?? '400001',
      area: json['area'] as String? ?? 'Fort',
      city: json['city'] as String? ?? 'Mumbai',
      state: json['state'] as String? ?? 'Maharashtra',
      zoneTier: tier,
      fromLiveApi: json['fromLiveApi'] as bool? ?? false,
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
    );
  }
}

class QuickServiceability {
  const QuickServiceability({
    required this.platform,
    required this.isServiceable,
    required this.etaMinutes,
    required this.etaLabel,
    required this.distanceKm,
    required this.deliveryFee,
    required this.handlingFee,
    required this.freeAbove,
    this.surgeNote,
    this.reason,
  });

  final StorePlatform platform;
  final bool isServiceable;
  final int etaMinutes;
  final String etaLabel;
  final double distanceKm;
  final int deliveryFee;
  final int handlingFee;
  final int freeAbove;
  final String? surgeNote;
  final String? reason;
}

class PlatformOffer {
  const PlatformOffer({
    required this.platform,
    required this.price,
    required this.mrp,
    required this.deliveryFee,
    required this.handlingFee,
    required this.etaLabel,
    required this.etaMinutes,
    required this.url,
    required this.inStock,
    required this.isServiceableAtPin,
    required this.rating,
    required this.reviewCount,
    this.bankOffer,
    this.offerNote,
    this.unavailabilityReason,
    this.distanceKm,
    this.sellerName,
    this.isLivePrice = false,
    this.inventoryCount,
    this.explicitStockKnown = false,
  });

  final StorePlatform platform;
  final double price;
  final double mrp;
  final double deliveryFee;
  final double handlingFee;
  final String etaLabel;
  final int etaMinutes;
  final String url;
  final bool inStock;
  final bool isServiceableAtPin;
  final double rating;
  final int reviewCount;
  final String? bankOffer;
  final String? offerNote;
  final String? unavailabilityReason;
  final double? distanceKm;
  final String? sellerName;
  final bool isLivePrice;
  final int? inventoryCount;
  final bool explicitStockKnown;

  double get effectivePrice => price + deliveryFee + handlingFee;

  double get totalFees => deliveryFee + handlingFee;

  int get discountPercent {
    if (mrp <= price || mrp <= 0) return 0;
    return (((mrp - price) / mrp) * 100).round();
  }

  bool get isAvailable => inStock && isServiceableAtPin;

  bool get isQuickDelivery => platform.isQuick;

  String get availabilityBadgeText {
    if (!isServiceableAtPin) return 'Not available at PIN';
    if (explicitStockKnown && !inStock) return 'Out of Stock';
    if (inventoryCount != null && inventoryCount! > 0) {
      return inventoryCount! <= 5
          ? 'In Stock · Only $inventoryCount left'
          : 'In Stock ($inventoryCount left)';
    }
    if (explicitStockKnown && inStock) return 'In Stock';
    return platform.isQuick ? 'Hub active · Check stock' : 'Ships pan-India';
  }
}

class ProductDeal {
  const ProductDeal({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.unitOrVariant,
    required this.iconName,
    required this.accentColor,
    required this.rating,
    required this.reviewCount,
    required this.priceHistory30d,
    required this.offers,
    required this.dataSource,
    required this.pinCode,
    this.imageUrl,
    this.quickEligible = true,
  });

  final String id;
  final String title;
  final String brand;
  final String category;
  final String unitOrVariant;
  final String iconName;
  final Color accentColor;
  final double rating;
  final int reviewCount;
  final List<double> priceHistory30d;
  final List<PlatformOffer> offers;
  final DataSourceKind dataSource;
  final String pinCode;
  final String? imageUrl;
  final bool quickEligible;

  List<PlatformOffer> get availableOffers =>
      offers.where((o) => o.isAvailable).toList();

  PlatformOffer? get bestOverallOffer {
    final pool = availableOffers;
    if (pool.isEmpty) return null;
    pool.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
    return pool.first;
  }

  PlatformOffer? get bestListedOffer {
    final pool = availableOffers;
    if (pool.isEmpty) return null;
    pool.sort((a, b) => a.price.compareTo(b.price));
    return pool.first;
  }

  PlatformOffer? get highestOffer {
    final pool = availableOffers;
    if (pool.isEmpty) return null;
    pool.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
    return pool.first;
  }

  PlatformOffer? get bestQuickOffer {
    final pool = availableOffers.where((o) => o.isQuickDelivery).toList();
    if (pool.isEmpty) return null;
    pool.sort((a, b) {
      final cmp = a.etaMinutes.compareTo(b.etaMinutes);
      if (cmp != 0) return cmp;
      return a.effectivePrice.compareTo(b.effectivePrice);
    });
    return pool.first;
  }

  PlatformOffer? get cheapestQuickOffer {
    final pool = availableOffers.where((o) => o.isQuickDelivery).toList();
    if (pool.isEmpty) return null;
    pool.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
    return pool.first;
  }

  PlatformOffer? get bestStandardOffer {
    final pool = availableOffers.where((o) => !o.isQuickDelivery).toList();
    if (pool.isEmpty) return null;
    pool.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
    return pool.first;
  }

  double get maxSavingsAcrossStores {
    final best = bestOverallOffer;
    final high = highestOffer;
    if (best == null || high == null) return 0;
    final diff = high.effectivePrice - best.effectivePrice;
    return diff > 0 ? diff : 0;
  }

  double get avg30dPrice {
    if (priceHistory30d.isEmpty) return bestOverallOffer?.price ?? 0;
    final sum = priceHistory30d.fold<double>(0, (acc, v) => acc + v);
    return sum / priceHistory30d.length;
  }

  double get min30dPrice {
    if (priceHistory30d.isEmpty) return bestOverallOffer?.price ?? 0;
    return priceHistory30d.reduce((a, b) => a < b ? a : b);
  }

  double get max30dPrice {
    if (priceHistory30d.isEmpty) return bestOverallOffer?.price ?? 0;
    return priceHistory30d.reduce((a, b) => a > b ? a : b);
  }

  bool get isNearAllTimeLow {
    final best = bestOverallOffer;
    if (best == null || priceHistory30d.isEmpty) return false;
    return best.price <= min30dPrice * 1.02;
  }
}

class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.brand,
    required this.targetPrice,
    required this.currentBestPrice,
    required this.bestPlatformName,
    required this.pinCode,
    required this.createdAt,
  });

  final String id;
  final String productId;
  final String productTitle;
  final String brand;
  final double targetPrice;
  final double currentBestPrice;
  final String bestPlatformName;
  final String pinCode;
  final DateTime createdAt;

  bool get isTriggered => currentBestPrice <= targetPrice;

  double get gapAmount =>
      isTriggered ? 0 : (currentBestPrice - targetPrice).clamp(0, double.infinity);

  PriceAlert copyWith({
    double? targetPrice,
    double? currentBestPrice,
    String? bestPlatformName,
    String? pinCode,
  }) {
    return PriceAlert(
      id: id,
      productId: productId,
      productTitle: productTitle,
      brand: brand,
      targetPrice: targetPrice ?? this.targetPrice,
      currentBestPrice: currentBestPrice ?? this.currentBestPrice,
      bestPlatformName: bestPlatformName ?? this.bestPlatformName,
      pinCode: pinCode ?? this.pinCode,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'productTitle': productTitle,
        'brand': brand,
        'targetPrice': targetPrice,
        'currentBestPrice': currentBestPrice,
        'bestPlatformName': bestPlatformName,
        'pinCode': pinCode,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PriceAlert.fromJson(Map<String, dynamic> json) => PriceAlert(
        id: json['id'] as String,
        productId: json['productId'] as String,
        productTitle: json['productTitle'] as String,
        brand: json['brand'] as String? ?? '',
        targetPrice: (json['targetPrice'] as num).toDouble(),
        currentBestPrice: (json['currentBestPrice'] as num).toDouble(),
        bestPlatformName: json['bestPlatformName'] as String? ?? '',
        pinCode: json['pinCode'] as String? ?? '400001',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
