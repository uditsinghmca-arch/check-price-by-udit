import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

class StorePlatforms {
  static const StorePlatform blinkit = StorePlatform(
    id: 'blinkit',
    name: 'Blinkit',
    shortName: 'Blinkit',
    initials: 'BL',
    type: PlatformType.quickDelivery,
    brandColor: Color(0xFFF7CB05),
    accentTextColor: Color(0xFF1A1A1A),
    tagline: '10-min instant delivery',
    domain: 'blinkit.com',
    searchUrlTemplate: 'https://blinkit.com/s/?q={query}',
    freeDeliveryThreshold: 199,
    baseDeliveryFee: 25,
    handlingFee: 5,
    supportsTier2: true,
    supportsTier3: false,
    quickCommerceApiName: 'BlinkIt',
  );

  static const StorePlatform zepto = StorePlatform(
    id: 'zepto',
    name: 'Zepto',
    shortName: 'Zepto',
    initials: 'ZP',
    type: PlatformType.quickDelivery,
    brandColor: Color(0xFF5D13B6),
    accentTextColor: Colors.white,
    tagline: '10-min grocery & electronics',
    domain: 'zeptonow.com',
    searchUrlTemplate: 'https://www.zeptonow.com/search?query={query}',
    freeDeliveryThreshold: 149,
    baseDeliveryFee: 25,
    handlingFee: 4,
    supportsTier2: true,
    supportsTier3: false,
    quickCommerceApiName: 'Zepto',
  );

  static const StorePlatform instamart = StorePlatform(
    id: 'instamart',
    name: 'Swiggy Instamart',
    shortName: 'Instamart',
    initials: 'IM',
    type: PlatformType.quickDelivery,
    brandColor: Color(0xFFFC8019),
    accentTextColor: Colors.white,
    tagline: 'Instant essentials in minutes',
    domain: 'swiggy.com/instamart',
    searchUrlTemplate: 'https://www.swiggy.com/instamart/search?custom_back=true&query={query}',
    freeDeliveryThreshold: 199,
    baseDeliveryFee: 30,
    handlingFee: 6,
    supportsTier2: true,
    supportsTier3: false,
    quickCommerceApiName: 'Swiggy',
  );

  static const StorePlatform flipkartMinutes = StorePlatform(
    id: 'flipkart_minutes',
    name: 'Flipkart Minutes',
    shortName: 'FK Minutes',
    initials: 'FM',
    type: PlatformType.quickDelivery,
    brandColor: Color(0xFF2874F0),
    accentTextColor: Colors.white,
    tagline: 'Tech & daily needs in 10–15m',
    domain: 'flipkart.com',
    searchUrlTemplate: 'https://www.flipkart.com/search?q={query}',
    freeDeliveryThreshold: 299,
    baseDeliveryFee: 20,
    handlingFee: 5,
    supportsTier2: false,
    supportsTier3: false,
    quickCommerceApiName: 'Minutes',
  );

  static const StorePlatform bbnow = StorePlatform(
    id: 'bbnow',
    name: 'BigBasket Now',
    shortName: 'BBNow',
    initials: 'BB',
    type: PlatformType.quickDelivery,
    brandColor: Color(0xFF689F38),
    accentTextColor: Colors.white,
    tagline: 'Express grocery in 15–30m',
    domain: 'bigbasket.com',
    searchUrlTemplate: 'https://www.bigbasket.com/ps/?q={query}',
    freeDeliveryThreshold: 299,
    baseDeliveryFee: 29,
    handlingFee: 5,
    supportsTier2: true,
    supportsTier3: false,
    quickCommerceApiName: 'BigBasket',
  );

  static const StorePlatform jiomartQuick = StorePlatform(
    id: 'jiomart_quick',
    name: 'JioMart Quick',
    shortName: 'JioMart',
    initials: 'JM',
    type: PlatformType.quickDelivery,
    brandColor: Color(0xFF0078AD),
    accentTextColor: Colors.white,
    tagline: 'Hyperlocal delivery in 30m',
    domain: 'jiomart.com',
    searchUrlTemplate: 'https://www.jiomart.com/search/{query}',
    freeDeliveryThreshold: 250,
    baseDeliveryFee: 19,
    handlingFee: 3,
    supportsTier2: true,
    supportsTier3: true,
    quickCommerceApiName: 'JioMart',
  );

  static const StorePlatform amazonFresh = StorePlatform(
    id: 'amazon_fresh',
    name: 'Amazon Fresh',
    shortName: 'AMZ Fresh',
    initials: 'AF',
    type: PlatformType.quickDelivery,
    brandColor: Color(0xFF007600),
    accentTextColor: Colors.white,
    tagline: '1–2 hr express slots',
    domain: 'amazon.in/fresh',
    searchUrlTemplate: 'https://www.amazon.in/s?k={query}&i=nowstore',
    freeDeliveryThreshold: 499,
    baseDeliveryFee: 29,
    handlingFee: 0,
    supportsTier2: true,
    supportsTier3: false,
    quickCommerceApiName: 'Amazon',
  );

  static const StorePlatform amazon = StorePlatform(
    id: 'amazon',
    name: 'Amazon.in',
    shortName: 'Amazon',
    initials: 'AZ',
    type: PlatformType.standard,
    brandColor: Color(0xFFFF9900),
    accentTextColor: Color(0xFF1A1A1A),
    tagline: 'Pan-India Prime delivery',
    domain: 'amazon.in',
    searchUrlTemplate: 'https://www.amazon.in/s?k={query}',
    freeDeliveryThreshold: 499,
    baseDeliveryFee: 40,
    supportsTier2: true,
    supportsTier3: true,
    quickCommerceApiName: 'Amazon',
  );

  static const StorePlatform flipkart = StorePlatform(
    id: 'flipkart',
    name: 'Flipkart',
    shortName: 'Flipkart',
    initials: 'FK',
    type: PlatformType.standard,
    brandColor: Color(0xFF2874F0),
    accentTextColor: Colors.white,
    tagline: 'Wide electronics & fashion',
    domain: 'flipkart.com',
    searchUrlTemplate: 'https://www.flipkart.com/search?q={query}',
    freeDeliveryThreshold: 500,
    baseDeliveryFee: 40,
    supportsTier2: true,
    supportsTier3: true,
    quickCommerceApiName: 'Flipkart',
  );

  static const StorePlatform croma = StorePlatform(
    id: 'croma',
    name: 'Croma',
    shortName: 'Croma',
    initials: 'CR',
    type: PlatformType.standard,
    brandColor: Color(0xFF00897B),
    accentTextColor: Colors.white,
    tagline: 'Tata electronics & store pickup',
    domain: 'croma.com',
    searchUrlTemplate: 'https://www.croma.com/searchB?q={query}%3Arelevance',
    freeDeliveryThreshold: 0,
    baseDeliveryFee: 0,
    supportsTier2: true,
    supportsTier3: false,
    quickCommerceApiName: 'Croma',
  );

  static const StorePlatform relianceDigital = StorePlatform(
    id: 'reliance_digital',
    name: 'Reliance Digital',
    shortName: 'Reliance',
    initials: 'RD',
    type: PlatformType.standard,
    brandColor: Color(0xFFE42529),
    accentTextColor: Colors.white,
    tagline: 'Express store dispatch',
    domain: 'reliancedigital.in',
    searchUrlTemplate: 'https://www.reliancedigital.in/search?q={query}:relevance',
    freeDeliveryThreshold: 0,
    baseDeliveryFee: 0,
    supportsTier2: true,
    supportsTier3: false,
    quickCommerceApiName: 'RelianceDigital',
  );

  static const StorePlatform myntra = StorePlatform(
    id: 'myntra',
    name: 'Myntra',
    shortName: 'Myntra',
    initials: 'MY',
    type: PlatformType.standard,
    brandColor: Color(0xFFFF3F6C),
    accentTextColor: Colors.white,
    tagline: 'Fashion, beauty & footwear',
    domain: 'myntra.com',
    searchUrlTemplate: 'https://www.myntra.com/{query}',
    freeDeliveryThreshold: 799,
    baseDeliveryFee: 49,
    supportsTier2: true,
    supportsTier3: true,
    quickCommerceApiName: 'Myntra',
  );

  static const StorePlatform ajio = StorePlatform(
    id: 'ajio',
    name: 'Ajio',
    shortName: 'Ajio',
    initials: 'AJ',
    type: PlatformType.standard,
    brandColor: Color(0xFF2C4152),
    accentTextColor: Colors.white,
    tagline: 'Curated apparel & sneakers',
    domain: 'ajio.com',
    searchUrlTemplate: 'https://www.ajio.com/search/?text={query}',
    freeDeliveryThreshold: 799,
    baseDeliveryFee: 49,
    supportsTier2: true,
    supportsTier3: true,
    quickCommerceApiName: 'AJIO',
  );

  static const StorePlatform tataCliq = StorePlatform(
    id: 'tata_cliq',
    name: 'Tata CLiQ',
    shortName: 'Tata CLiQ',
    initials: 'TC',
    type: PlatformType.standard,
    brandColor: Color(0xFFDA1C5C),
    accentTextColor: Colors.white,
    tagline: 'Authentic brands & luxury',
    domain: 'tatacliq.com',
    searchUrlTemplate: 'https://www.tatacliq.com/search/?searchCategory=all&text={query}',
    freeDeliveryThreshold: 499,
    baseDeliveryFee: 49,
    supportsTier2: true,
    supportsTier3: true,
    quickCommerceApiName: 'TataCliq',
  );

  static const List<StorePlatform> quickPlatforms = [
    blinkit,
    zepto,
    instamart,
    flipkartMinutes,
    bbnow,
    jiomartQuick,
    amazonFresh,
  ];

  static const List<StorePlatform> standardPlatforms = [
    amazon,
    flipkart,
    croma,
    relianceDigital,
    myntra,
    ajio,
    tataCliq,
  ];

  static const List<StorePlatform> all = [
    ...quickPlatforms,
    ...standardPlatforms,
  ];

  static StorePlatform? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Matches a merchant name returned from live Google Shopping API results.
  static StorePlatform matchMerchant(String sourceName) {
    final s = sourceName.toLowerCase();
    if (s.contains('blinkit')) return blinkit;
    if (s.contains('zepto')) return zepto;
    if (s.contains('instamart') || s.contains('swiggy')) return instamart;
    if (s.contains('flipkart minutes')) return flipkartMinutes;
    if (s.contains('bigbasket') || s.contains('bbnow')) return bbnow;
    if (s.contains('jiomart')) return jiomartQuick;
    if (s.contains('amazon fresh')) return amazonFresh;
    if (s.contains('amazon')) return amazon;
    if (s.contains('flipkart')) return flipkart;
    if (s.contains('croma')) return croma;
    if (s.contains('reliance')) return relianceDigital;
    if (s.contains('myntra')) return myntra;
    if (s.contains('ajio')) return ajio;
    if (s.contains('tata cliq') || s.contains('tatacliq')) return tataCliq;

    final initials = sourceName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final hash = sourceName.hashCode.abs();
    const palette = [
      Color(0xFF3949AB),
      Color(0xFF00838F),
      Color(0xFF6A1B9A),
      Color(0xFFAD1457),
      Color(0xFF2E7D32),
      Color(0xFF455A64),
    ];
    return StorePlatform(
      id: 'ext_${s.replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
      name: sourceName,
      shortName: sourceName.length > 12 ? sourceName.substring(0, 12) : sourceName,
      initials: initials.isEmpty ? 'ST' : initials,
      type: PlatformType.standard,
      brandColor: palette[hash % palette.length],
      accentTextColor: Colors.white,
      tagline: 'Online marketplace',
      domain: s.replaceAll(' ', ''),
      searchUrlTemplate: 'https://www.google.co.in/search?q={query}',
    );
  }
}

class IndianPinCodes {
  static const PinCodeInfo defaultPin = PinCodeInfo(
    pinCode: '400001',
    area: 'Fort',
    city: 'Mumbai',
    state: 'Maharashtra',
    zoneTier: ZoneTier.metro,
  );

  static const List<PinCodeInfo> presets = [
    PinCodeInfo(
      pinCode: '400001',
      area: 'Fort',
      city: 'Mumbai',
      state: 'Maharashtra',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '400050',
      area: 'Bandra West',
      city: 'Mumbai',
      state: 'Maharashtra',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '560034',
      area: 'Koramangala',
      city: 'Bengaluru',
      state: 'Karnataka',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '560001',
      area: 'MG Road',
      city: 'Bengaluru',
      state: 'Karnataka',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '110001',
      area: 'Connaught Place',
      city: 'New Delhi',
      state: 'Delhi',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '110016',
      area: 'Hauz Khas',
      city: 'New Delhi',
      state: 'Delhi',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '122001',
      area: 'DLF Phase / Sector 14',
      city: 'Gurugram',
      state: 'Haryana',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '201301',
      area: 'Sector 18',
      city: 'Noida',
      state: 'Uttar Pradesh',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '500081',
      area: 'Hitech City',
      city: 'Hyderabad',
      state: 'Telangana',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '411014',
      area: 'Viman Nagar',
      city: 'Pune',
      state: 'Maharashtra',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '600001',
      area: 'George Town',
      city: 'Chennai',
      state: 'Tamil Nadu',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '700001',
      area: 'Dalhousie',
      city: 'Kolkata',
      state: 'West Bengal',
      zoneTier: ZoneTier.metro,
    ),
    PinCodeInfo(
      pinCode: '302001',
      area: 'MI Road',
      city: 'Jaipur',
      state: 'Rajasthan',
      zoneTier: ZoneTier.tier2,
    ),
    PinCodeInfo(
      pinCode: '380009',
      area: 'Navrangpura',
      city: 'Ahmedabad',
      state: 'Gujarat',
      zoneTier: ZoneTier.tier2,
    ),
    PinCodeInfo(
      pinCode: '226001',
      area: 'Hazratganj',
      city: 'Lucknow',
      state: 'Uttar Pradesh',
      zoneTier: ZoneTier.tier2,
    ),
    PinCodeInfo(
      pinCode: '452001',
      area: 'Vijay Nagar',
      city: 'Indore',
      state: 'Madhya Pradesh',
      zoneTier: ZoneTier.tier2,
    ),
    PinCodeInfo(
      pinCode: '682001',
      area: 'Fort Kochi',
      city: 'Kochi',
      state: 'Kerala',
      zoneTier: ZoneTier.tier2,
    ),
    PinCodeInfo(
      pinCode: '160017',
      area: 'Sector 17',
      city: 'Chandigarh',
      state: 'Chandigarh',
      zoneTier: ZoneTier.tier2,
    ),
    PinCodeInfo(
      pinCode: '175131',
      area: 'Mall Road',
      city: 'Manali',
      state: 'Himachal Pradesh',
      zoneTier: ZoneTier.tier3,
    ),
  ];

  static final Map<String, PinCodeInfo> _byCode = {
    for (final p in presets) p.pinCode: p,
  };

  static const Set<String> _metroPrefixes = {
    '110', '122', '201', '400', '401', '411', '500', '560', '600', '700',
  };

  static const Set<String> _tier2Prefixes = {
    '141', '143', '160', '226', '248', '282', '302', '313', '380', '395',
    '440', '452', '462', '492', '530', '625', '641', '682', '695', '751',
    '781', '800', '834',
  };

  static ZoneTier inferZoneTier(String pinCode, {String? cityHint}) {
    final preset = _byCode[pinCode];
    if (preset != null) return preset.zoneTier;

    if (cityHint != null) {
      final c = cityHint.toLowerCase();
      if (const [
        'mumbai', 'delhi', 'new delhi', 'bengaluru', 'bangalore', 'hyderabad',
        'chennai', 'kolkata', 'pune', 'gurugram', 'gurgaon', 'noida', 'thane',
      ].any((m) => c.contains(m))) {
        return ZoneTier.metro;
      }
      if (const [
        'jaipur', 'ahmedabad', 'lucknow', 'indore', 'bhopal', 'surat', 'kochi',
        'chandigarh', 'nagpur', 'patna', 'bhubaneswar', 'coimbatore', 'guwahati',
        'dehradun', 'vadodara', 'ludhiana', 'visakhapatnam', 'mysuru', 'kanpur',
      ].any((m) => c.contains(m))) {
        return ZoneTier.tier2;
      }
    }

    if (pinCode.length >= 3) {
      final prefix3 = pinCode.substring(0, 3);
      if (_metroPrefixes.contains(prefix3)) return ZoneTier.metro;
      if (_tier2Prefixes.contains(prefix3)) return ZoneTier.tier2;
    }
    return ZoneTier.tier3;
  }

  static PinCodeInfo? exactMatch(String pinCode) => _byCode[pinCode];

  static PinCodeInfo offlineLookup(String pinCode) {
    final exact = _byCode[pinCode];
    if (exact != null) return exact;

    final first2 = pinCode.substring(0, 2);
    final circle = switch (first2) {
      '11' => ('Delhi NCR', 'Delhi'),
      '12' || '13' => ('Haryana Hub', 'Haryana'),
      '14' || '15' => ('Punjab Region', 'Punjab'),
      '16' => ('Chandigarh', 'Chandigarh'),
      '17' => ('Himachal Region', 'Himachal Pradesh'),
      '20' => ('Noida / West UP', 'Uttar Pradesh'),
      '22' => ('Lucknow Region', 'Uttar Pradesh'),
      '30' || '31' || '32' => ('Rajasthan Hub', 'Rajasthan'),
      '38' || '39' => ('Gujarat Hub', 'Gujarat'),
      '40' || '41' => ('Mumbai / Pune Circle', 'Maharashtra'),
      '44' => ('Nagpur Region', 'Maharashtra'),
      '45' || '46' => ('MP Hub', 'Madhya Pradesh'),
      '50' => ('Hyderabad Circle', 'Telangana'),
      '56' || '57' => ('Karnataka Circle', 'Karnataka'),
      '60' || '62' || '64' => ('Tamil Nadu Circle', 'Tamil Nadu'),
      '67' || '68' || '69' => ('Kerala Circle', 'Kerala'),
      '70' || '71' => ('Kolkata Circle', 'West Bengal'),
      '75' => ('Odisha Hub', 'Odisha'),
      '78' => ('Assam Hub', 'Assam'),
      '80' => ('Bihar Hub', 'Bihar'),
      _ => ('India Postal Zone', 'India'),
    };
    return PinCodeInfo(
      pinCode: pinCode,
      area: 'PIN $pinCode',
      city: circle.$1,
      state: circle.$2,
      zoneTier: inferZoneTier(pinCode),
    );
  }

  static bool isValidPinCode(String value) {
    return RegExp(r'^[1-9][0-9]{5}$').hasMatch(value.trim());
  }

  /// Deterministic hyperlocal serviceability calculator for quick-delivery apps.
  static QuickServiceability evaluateQuickServiceability({
    required StorePlatform platform,
    required PinCodeInfo pinInfo,
    double orderValue = 0,
  }) {
    final seed = _stableHash('${platform.id}:${pinInfo.pinCode}');
    final tier = pinInfo.zoneTier;

    bool serviceable;
    String? reason;
    if (tier == ZoneTier.metro) {
      serviceable = true;
    } else if (tier == ZoneTier.tier2) {
      serviceable = platform.supportsTier2 && (seed % 10 != 0);
      if (!serviceable) {
        reason = platform.supportsTier2
            ? 'Dark store temporarily at capacity for ${pinInfo.pinCode}'
            : '${platform.shortName} serves metro PIN codes only';
      }
    } else {
      serviceable = platform.supportsTier3 && (seed % 3 != 0);
      if (!serviceable) {
        reason = 'Quick delivery not active at ${pinInfo.pinCode} yet';
      }
    }

    if (!serviceable) {
      return QuickServiceability(
        platform: platform,
        isServiceable: false,
        etaMinutes: 9999,
        etaLabel: 'Not available',
        distanceKm: 0,
        deliveryFee: platform.baseDeliveryFee,
        handlingFee: platform.handlingFee,
        freeAbove: platform.freeDeliveryThreshold,
        reason: reason,
      );
    }

    final (minEta, maxEta, maxDist) = switch (platform.id) {
      'blinkit' => (8, tier == ZoneTier.metro ? 15 : 22, tier == ZoneTier.metro ? 2.4 : 3.6),
      'zepto' => (9, tier == ZoneTier.metro ? 14 : 21, tier == ZoneTier.metro ? 2.2 : 3.4),
      'instamart' => (10, tier == ZoneTier.metro ? 18 : 25, tier == ZoneTier.metro ? 2.6 : 4.0),
      'flipkart_minutes' => (10, 16, 2.5),
      'bbnow' => (15, tier == ZoneTier.metro ? 28 : 38, tier == ZoneTier.metro ? 3.5 : 4.8),
      'jiomart_quick' => (22, tier == ZoneTier.metro ? 35 : 50, tier == ZoneTier.metro ? 4.2 : 6.0),
      'amazon_fresh' => (55, tier == ZoneTier.metro ? 95 : 120, 6.5),
      _ => (20, 40, 3.0),
    };

    final eta = minEta + (seed % (maxEta - minEta + 1));
    final distance = 0.6 + ((seed % 100) / 100.0) * (maxDist - 0.6);
    final freeAbove = platform.freeDeliveryThreshold;
    final qualifiesFree = orderValue >= freeAbove && freeAbove > 0;
    final isSurge = (seed % 9 == 0) && eta >= 14;
    final deliveryFee = qualifiesFree ? 0 : platform.baseDeliveryFee + (isSurge ? 10 : 0);

    final etaLabel = eta >= 60
        ? '${(eta / 60).toStringAsFixed(eta % 60 == 0 ? 0 : 1)} hr slot'
        : '$eta mins';

    return QuickServiceability(
      platform: platform,
      isServiceable: true,
      etaMinutes: eta,
      etaLabel: etaLabel,
      distanceKm: double.parse(distance.toStringAsFixed(1)),
      deliveryFee: deliveryFee,
      handlingFee: qualifiesFree && platform.id == 'amazon_fresh' ? 0 : platform.handlingFee,
      freeAbove: freeAbove,
      surgeNote: isSurge ? 'High demand (+₹10 surge)' : null,
    );
  }

  static List<QuickServiceability> quickMatrixForPin(PinCodeInfo pinInfo) {
    return StorePlatforms.quickPlatforms
        .map((p) => evaluateQuickServiceability(platform: p, pinInfo: pinInfo))
        .toList();
  }

  /// Resolves approximate coordinates for live hyperlocal quick-commerce APIs.
  static (double, double) coordsForPin(PinCodeInfo pinInfo) {
    if (pinInfo.lat != null && pinInfo.lon != null) {
      return (pinInfo.lat!, pinInfo.lon!);
    }
    final pin = pinInfo.pinCode;
    final prefix3 = pin.length >= 3 ? pin.substring(0, 3) : pin;
    final prefix2 = pin.length >= 2 ? pin.substring(0, 2) : pin;
    final exactPrefix = switch (prefix3) {
      '400' => (19.0760, 72.8777), // Mumbai
      '401' => (19.2813, 72.8562), // Thane / Mira
      '411' => (18.5204, 73.8567), // Pune
      '560' => (12.9352, 77.6245), // Bengaluru
      '110' => (28.6139, 77.2090), // New Delhi
      '122' => (28.4595, 77.0266), // Gurugram
      '201' => (28.5355, 77.3910), // Noida
      '160' => (30.7046, 76.7179), // Chandigarh / Mohali
      '500' => (17.3850, 78.4867), // Hyderabad
      '600' => (13.0827, 80.2707), // Chennai
      '700' => (22.5726, 88.3639), // Kolkata
      '302' => (26.9124, 75.7873), // Jaipur
      '380' => (23.0225, 72.5714), // Ahmedabad
      '226' => (26.8467, 80.9462), // Lucknow
      '452' => (22.7196, 75.8577), // Indore
      '682' => (9.9312, 76.2673),  // Kochi
      '175' => (32.2396, 77.1887), // Manali
      '141' => (30.9010, 75.8573), // Ludhiana
      '143' => (31.6340, 74.8723), // Amritsar
      '440' => (21.1458, 79.0882), // Nagpur
      '395' => (21.1702, 72.8311), // Surat
      _ => null,
    };
    if (exactPrefix != null) return exactPrefix;
    return switch (prefix2) {
      '11' => (28.6139, 77.2090),
      '12' || '13' => (28.4595, 77.0266),
      '14' || '15' || '16' => (30.7333, 76.7794),
      '20' || '22' => (26.8467, 80.9462),
      '30' || '31' || '32' => (26.9124, 75.7873),
      '38' || '39' => (23.0225, 72.5714),
      '40' || '41' || '44' => (19.0760, 72.8777),
      '45' || '46' => (22.7196, 75.8577),
      '50' => (17.3850, 78.4867),
      '56' || '57' => (12.9716, 77.5946),
      '60' || '62' || '64' => (13.0827, 80.2707),
      '67' || '68' || '69' => (9.9312, 76.2673),
      '70' || '71' => (22.5726, 88.3639),
      _ => (28.6139, 77.2090),
    };
  }

  static int _stableHash(String input) {
    var h = 2166136261;
    for (var i = 0; i < input.length; i++) {
      h ^= input.codeUnitAt(i);
      h = (h * 16777619) & 0x7fffffff;
    }
    return h;
  }
}
