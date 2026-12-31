import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import 'platforms_and_pincodes.dart';

class _SeedOffer {
  const _SeedOffer({
    required this.platformId,
    required this.price,
    required this.mrp,
    this.bankOffer,
    this.offerNote,
    this.rating = 4.4,
    this.reviewCount = 1200,
    this.standardEtaDays = 2,
  });

  final String platformId;
  final double price;
  final double mrp;
  final String? bankOffer;
  final String? offerNote;
  final double rating;
  final int reviewCount;
  final int standardEtaDays;
}

class _SeedProduct {
  const _SeedProduct({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.unitOrVariant,
    required this.iconName,
    required this.accentColor,
    required this.rating,
    required this.reviewCount,
    required this.keywords,
    required this.priceHistory30d,
    required this.offers,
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
  final List<String> keywords;
  final List<double> priceHistory30d;
  final List<_SeedOffer> offers;
  final bool quickEligible;
}

class SampleCatalog {
  static const List<String> categories = [
    'All',
    'Quick Grocery',
    'Electronics',
    'Audio',
    'Fashion',
    'Beauty',
    'Home',
  ];

  static const List<_SeedProduct> _seeds = [
    _SeedProduct(
      id: 'iphone-16-128',
      title: 'Apple iPhone 16 (128 GB)',
      brand: 'Apple',
      category: 'Electronics',
      unitOrVariant: '128 GB · Ultramarine',
      iconName: 'phone',
      accentColor: Color(0xFF2E5AAC),
      rating: 4.7,
      reviewCount: 18420,
      keywords: ['iphone', 'iphone 16', 'apple', 'phone', 'smartphone', 'mobile'],
      priceHistory30d: [
        79900, 79900, 77900, 76900, 76900, 74900, 75400, 74900, 73900, 72999,
        73499, 72999, 71900, 72400, 71900, 70999,
      ],
      offers: [
        _SeedOffer(
          platformId: 'flipkart',
          price: 70999,
          mrp: 79900,
          bankOffer: '₹4,000 off on HDFC & SBI Credit Cards',
          offerNote: 'No-cost EMI up to 6 mo',
          rating: 4.7,
          reviewCount: 9820,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'amazon',
          price: 71900,
          mrp: 79900,
          bankOffer: '5% cashback on Amazon Pay ICICI',
          offerNote: 'Free Prime delivery',
          rating: 4.6,
          reviewCount: 6210,
          standardEtaDays: 1,
        ),
        _SeedOffer(
          platformId: 'croma',
          price: 72490,
          mrp: 79900,
          bankOffer: '₹3,000 instant Tata Neu HDFC discount',
          offerNote: 'Free store pickup',
          rating: 4.5,
          reviewCount: 1120,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'reliance_digital',
          price: 72900,
          mrp: 79900,
          bankOffer: '₹2,500 off on ICICI cards',
          rating: 4.5,
          reviewCount: 840,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'tata_cliq',
          price: 73499,
          mrp: 79900,
          offerNote: 'CLiQ Care warranty add-on',
          rating: 4.4,
          reviewCount: 430,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 73900,
          mrp: 79900,
          offerNote: 'Seal-pack electronics · Open-box OTP',
          bankOffer: '₹2,000 off on Kotak cards',
          rating: 4.6,
          reviewCount: 510,
        ),
        _SeedOffer(
          platformId: 'zepto',
          price: 74490,
          mrp: 79900,
          offerNote: 'Instant dark-store dispatch',
          rating: 4.5,
          reviewCount: 390,
        ),
        _SeedOffer(
          platformId: 'flipkart_minutes',
          price: 72499,
          mrp: 79900,
          bankOffer: '₹3,000 off on Axis Flipkart card',
          offerNote: 'Open-box verification at door',
          rating: 4.6,
          reviewCount: 640,
        ),
      ],
    ),
    _SeedProduct(
      id: 'amul-taaza-1l',
      title: 'Amul Taaza Toned Milk',
      brand: 'Amul',
      category: 'Quick Grocery',
      unitOrVariant: '1 L · Tetra Pack',
      iconName: 'milk',
      accentColor: Color(0xFF0077B6),
      rating: 4.6,
      reviewCount: 48200,
      keywords: ['amul', 'milk', 'taaza', 'dairy', 'grocery', 'toned milk'],
      priceHistory30d: [
        74, 74, 74, 72, 72, 70, 72, 71, 69, 69, 70, 68, 69, 68, 67, 68,
      ],
      offers: [
        _SeedOffer(
          platformId: 'zepto',
          price: 68,
          mrp: 74,
          offerNote: 'Fresh batch · 6+ mo expiry',
          rating: 4.7,
          reviewCount: 16400,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 69,
          mrp: 74,
          offerNote: 'Free delivery above ₹199',
          rating: 4.6,
          reviewCount: 18900,
        ),
        _SeedOffer(
          platformId: 'instamart',
          price: 70,
          mrp: 74,
          bankOffer: 'Extra 10% off w/ Swiggy HDFC',
          rating: 4.5,
          reviewCount: 8400,
        ),
        _SeedOffer(
          platformId: 'bbnow',
          price: 67,
          mrp: 74,
          offerNote: 'Lowest unit price · Value pack',
          rating: 4.6,
          reviewCount: 5200,
        ),
        _SeedOffer(
          platformId: 'jiomart_quick',
          price: 66,
          mrp: 74,
          offerNote: 'Smart Bazaar price match',
          rating: 4.3,
          reviewCount: 3100,
        ),
        _SeedOffer(
          platformId: 'amazon_fresh',
          price: 69,
          mrp: 74,
          offerNote: 'Subscribe & Save 5% extra',
          rating: 4.5,
          reviewCount: 4100,
        ),
        _SeedOffer(
          platformId: 'flipkart_minutes',
          price: 70,
          mrp: 74,
          rating: 4.4,
          reviewCount: 980,
        ),
      ],
    ),
    _SeedProduct(
      id: 'airpods-pro-2',
      title: 'Apple AirPods Pro (2nd Gen)',
      brand: 'Apple',
      category: 'Audio',
      unitOrVariant: 'USB-C · MagSafe Case',
      iconName: 'earbuds',
      accentColor: Color(0xFF0A7E64),
      rating: 4.8,
      reviewCount: 22900,
      keywords: ['airpods', 'airpods pro', 'apple', 'earbuds', 'anc', 'audio'],
      priceHistory30d: [
        24900, 24900, 23499, 22999, 21999, 22499, 21499, 20999, 20499, 19999,
        20499, 19499, 19999, 18999, 19490, 18999,
      ],
      offers: [
        _SeedOffer(
          platformId: 'amazon',
          price: 18999,
          mrp: 24900,
          bankOffer: '₹1,500 off on ICICI & SBI cards',
          offerNote: 'Lowest in 30 days',
          rating: 4.8,
          reviewCount: 11200,
          standardEtaDays: 1,
        ),
        _SeedOffer(
          platformId: 'flipkart',
          price: 19499,
          mrp: 24900,
          bankOffer: '₹1,250 off on Axis cards',
          rating: 4.7,
          reviewCount: 7300,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'croma',
          price: 19990,
          mrp: 24900,
          offerNote: '10% Tata Neu coins back',
          rating: 4.6,
          reviewCount: 1950,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'reliance_digital',
          price: 20490,
          mrp: 24900,
          rating: 4.5,
          reviewCount: 1180,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 20999,
          mrp: 24900,
          offerNote: 'Instant Apple warranty check',
          rating: 4.7,
          reviewCount: 640,
        ),
        _SeedOffer(
          platformId: 'zepto',
          price: 21490,
          mrp: 24900,
          offerNote: 'In stock at nearest hub',
          rating: 4.6,
          reviewCount: 490,
        ),
        _SeedOffer(
          platformId: 'instamart',
          price: 21999,
          mrp: 24900,
          rating: 4.5,
          reviewCount: 310,
        ),
        _SeedOffer(
          platformId: 'flipkart_minutes',
          price: 19799,
          mrp: 24900,
          offerNote: 'Fastest metro tech deal',
          rating: 4.6,
          reviewCount: 520,
        ),
      ],
    ),
    _SeedProduct(
      id: 'fortune-oil-5l',
      title: 'Fortune Sunlite Sunflower Oil',
      brand: 'Fortune',
      category: 'Quick Grocery',
      unitOrVariant: '5 L · Jar Pack',
      iconName: 'oil',
      accentColor: Color(0xFFD97706),
      rating: 4.5,
      reviewCount: 34100,
      keywords: ['fortune', 'oil', 'sunflower', 'cooking oil', 'grocery', 'kitchen'],
      priceHistory30d: [
        795, 780, 775, 760, 765, 749, 755, 745, 735, 729, 740, 725, 719, 729,
        715, 719,
      ],
      offers: [
        _SeedOffer(
          platformId: 'jiomart_quick',
          price: 709,
          mrp: 875,
          offerNote: 'Free delivery included',
          rating: 4.4,
          reviewCount: 9200,
        ),
        _SeedOffer(
          platformId: 'bbnow',
          price: 719,
          mrp: 875,
          bankOffer: '₹50 cashback on Tata Neu UPI',
          rating: 4.6,
          reviewCount: 7800,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 729,
          mrp: 875,
          offerNote: 'Heavy-item safe packing',
          rating: 4.5,
          reviewCount: 6400,
        ),
        _SeedOffer(
          platformId: 'zepto',
          price: 735,
          mrp: 875,
          rating: 4.5,
          reviewCount: 4900,
        ),
        _SeedOffer(
          platformId: 'instamart',
          price: 742,
          mrp: 875,
          rating: 4.4,
          reviewCount: 3100,
        ),
        _SeedOffer(
          platformId: 'amazon_fresh',
          price: 725,
          mrp: 875,
          offerNote: '₹30 coupon on app',
          rating: 4.5,
          reviewCount: 5400,
        ),
        _SeedOffer(
          platformId: 'amazon',
          price: 715,
          mrp: 875,
          offerNote: 'Free delivery w/ Prime',
          rating: 4.5,
          reviewCount: 8300,
          standardEtaDays: 2,
        ),
      ],
    ),
    _SeedProduct(
      id: 'sony-xm5',
      title: 'Sony WH-1000XM5 Headphones',
      brand: 'Sony',
      category: 'Audio',
      unitOrVariant: 'ANC · Matte Black',
      iconName: 'headphones',
      accentColor: Color(0xFF1F2937),
      rating: 4.7,
      reviewCount: 9420,
      keywords: ['sony', 'xm5', 'wh-1000xm5', 'headphones', 'anc', 'wireless'],
      priceHistory30d: [
        29990, 29990, 28990, 27990, 28490, 27490, 26990, 27490, 26490, 25990,
        26490, 25990, 25490, 24990, 25490, 24990,
      ],
      quickEligible: false,
      offers: [
        _SeedOffer(
          platformId: 'amazon',
          price: 24990,
          mrp: 34990,
          bankOffer: '₹2,000 off on HDFC cards',
          offerNote: 'Lowest in 60 days',
          rating: 4.7,
          reviewCount: 4120,
          standardEtaDays: 1,
        ),
        _SeedOffer(
          platformId: 'croma',
          price: 25490,
          mrp: 34990,
          bankOffer: '₹1,500 Tata Neu discount',
          rating: 4.6,
          reviewCount: 1620,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'flipkart',
          price: 25999,
          mrp: 34990,
          offerNote: 'Free Sony 1-yr warranty',
          rating: 4.6,
          reviewCount: 2430,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'reliance_digital',
          price: 26490,
          mrp: 34990,
          rating: 4.5,
          reviewCount: 740,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'tata_cliq',
          price: 26990,
          mrp: 34990,
          offerNote: 'EMI starting ₹2,249/mo',
          rating: 4.5,
          reviewCount: 510,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'flipkart_minutes',
          price: 26999,
          mrp: 34990,
          offerNote: 'Limited metro stock',
          rating: 4.6,
          reviewCount: 145,
        ),
      ],
    ),
    _SeedProduct(
      id: 'boat-airdopes-141',
      title: 'boAt Airdopes 141 ANC',
      brand: 'boAt',
      category: 'Audio',
      unitOrVariant: '42H Playtime · Bold Black',
      iconName: 'earbuds',
      accentColor: Color(0xFFB91C1C),
      rating: 4.2,
      reviewCount: 112400,
      keywords: ['boat', 'airdopes', '141', 'earbuds', 'tws', 'bluetooth'],
      priceHistory30d: [
        1499, 1399, 1299, 1349, 1199, 1249, 1149, 1099, 1149, 1099, 1049, 999,
        1049, 999, 999, 999,
      ],
      offers: [
        _SeedOffer(
          platformId: 'flipkart',
          price: 999,
          mrp: 3490,
          bankOffer: '5% cashback on Axis card',
          rating: 4.2,
          reviewCount: 56000,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'amazon',
          price: 1049,
          mrp: 3490,
          offerNote: 'Prime same/next day',
          rating: 4.2,
          reviewCount: 41000,
          standardEtaDays: 1,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 1099,
          mrp: 3490,
          offerNote: '1-yr warranty card inside',
          rating: 4.3,
          reviewCount: 4200,
        ),
        _SeedOffer(
          platformId: 'zepto',
          price: 1049,
          mrp: 3490,
          offerNote: 'Flash deal at dark store',
          rating: 4.3,
          reviewCount: 3800,
        ),
        _SeedOffer(
          platformId: 'instamart',
          price: 1129,
          mrp: 3490,
          rating: 4.1,
          reviewCount: 1950,
        ),
        _SeedOffer(
          platformId: 'flipkart_minutes',
          price: 1029,
          mrp: 3490,
          offerNote: 'Fastest metro deal',
          rating: 4.2,
          reviewCount: 1320,
        ),
        _SeedOffer(
          platformId: 'myntra',
          price: 1199,
          mrp: 3490,
          rating: 4.1,
          reviewCount: 2800,
          standardEtaDays: 3,
        ),
      ],
    ),
    _SeedProduct(
      id: 'samsung-s25-256',
      title: 'Samsung Galaxy S25 5G (256 GB)',
      brand: 'Samsung',
      category: 'Electronics',
      unitOrVariant: '256 GB · Icyblue',
      iconName: 'phone',
      accentColor: Color(0xFF1E3A8A),
      rating: 4.6,
      reviewCount: 6840,
      keywords: ['samsung', 's25', 'galaxy', '5g', 'phone', 'android'],
      priceHistory30d: [
        80999, 80999, 78999, 77999, 76999, 76499, 75999, 74999, 75499, 74999,
        73999, 73499, 72999, 73499, 72999, 72499,
      ],
      offers: [
        _SeedOffer(
          platformId: 'amazon',
          price: 72499,
          mrp: 80999,
          bankOffer: '₹6,000 instant HDFC discount',
          offerNote: 'Exchange bonus up to ₹8,000',
          rating: 4.6,
          reviewCount: 3120,
          standardEtaDays: 1,
        ),
        _SeedOffer(
          platformId: 'reliance_digital',
          price: 73499,
          mrp: 80999,
          bankOffer: '₹5,000 cashback on ICICI',
          rating: 4.5,
          reviewCount: 980,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'croma',
          price: 73990,
          mrp: 80999,
          offerNote: 'Free Galaxy Care check',
          rating: 4.5,
          reviewCount: 840,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'flipkart',
          price: 73999,
          mrp: 80999,
          bankOffer: 'No-cost EMI up to 9 mo',
          rating: 4.6,
          reviewCount: 1640,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 75999,
          mrp: 80999,
          offerNote: 'Sealed box · 12-min delivery',
          rating: 4.5,
          reviewCount: 190,
        ),
        _SeedOffer(
          platformId: 'flipkart_minutes',
          price: 74999,
          mrp: 80999,
          offerNote: 'Open-box delivery',
          rating: 4.5,
          reviewCount: 220,
        ),
      ],
    ),
    _SeedProduct(
      id: 'tata-tea-gold-1kg',
      title: 'Tata Tea Gold Assam Tea',
      brand: 'Tata',
      category: 'Quick Grocery',
      unitOrVariant: '1 kg · Pouch',
      iconName: 'tea',
      accentColor: Color(0xFF065F46),
      rating: 4.6,
      reviewCount: 29800,
      keywords: ['tata tea', 'tea', 'chai', 'gold', 'grocery', 'beverage'],
      priceHistory30d: [
        625, 615, 599, 605, 590, 585, 595, 579, 575, 580, 569, 565, 572, 559,
        565, 559,
      ],
      offers: [
        _SeedOffer(
          platformId: 'bbnow',
          price: 549,
          mrp: 685,
          offerNote: 'Member savings applied',
          rating: 4.6,
          reviewCount: 7400,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 565,
          mrp: 685,
          rating: 4.6,
          reviewCount: 6800,
        ),
        _SeedOffer(
          platformId: 'zepto',
          price: 559,
          mrp: 685,
          offerNote: 'Super Saver deal',
          rating: 4.5,
          reviewCount: 5100,
        ),
        _SeedOffer(
          platformId: 'jiomart_quick',
          price: 545,
          mrp: 685,
          offerNote: 'Best hyperlocal value',
          rating: 4.4,
          reviewCount: 4100,
        ),
        _SeedOffer(
          platformId: 'instamart',
          price: 575,
          mrp: 685,
          rating: 4.4,
          reviewCount: 2900,
        ),
        _SeedOffer(
          platformId: 'amazon_fresh',
          price: 555,
          mrp: 685,
          offerNote: 'Subscribe & Save extra 5%',
          rating: 4.6,
          reviewCount: 3500,
        ),
      ],
    ),
    _SeedProduct(
      id: 'cadbury-silk-oreo',
      title: 'Cadbury Dairy Milk Silk Oreo',
      brand: 'Cadbury',
      category: 'Quick Grocery',
      unitOrVariant: '130 g · Chocolate Bar',
      iconName: 'chocolate',
      accentColor: Color(0xFF5B21B6),
      rating: 4.7,
      reviewCount: 54200,
      keywords: ['cadbury', 'silk', 'oreo', 'chocolate', 'dairy milk', 'sweet'],
      priceHistory30d: [
        195, 195, 185, 180, 179, 185, 175, 172, 169, 175, 169, 165, 170, 164,
        165, 162,
      ],
      offers: [
        _SeedOffer(
          platformId: 'zepto',
          price: 162,
          mrp: 195,
          offerNote: 'Chilled ice-pack transit',
          rating: 4.7,
          reviewCount: 15200,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 165,
          mrp: 195,
          offerNote: 'Free delivery above ₹199',
          rating: 4.7,
          reviewCount: 18400,
        ),
        _SeedOffer(
          platformId: 'instamart',
          price: 168,
          mrp: 195,
          offerNote: 'Ice-pack protected',
          rating: 4.6,
          reviewCount: 9300,
        ),
        _SeedOffer(
          platformId: 'bbnow',
          price: 170,
          mrp: 195,
          rating: 4.5,
          reviewCount: 4100,
        ),
        _SeedOffer(
          platformId: 'jiomart_quick',
          price: 160,
          mrp: 195,
          rating: 4.4,
          reviewCount: 2800,
        ),
        _SeedOffer(
          platformId: 'amazon_fresh',
          price: 169,
          mrp: 195,
          rating: 4.5,
          reviewCount: 4400,
        ),
      ],
    ),
    _SeedProduct(
      id: 'nike-air-max-excee',
      title: 'Nike Air Max Excee Sneakers',
      brand: 'Nike',
      category: 'Fashion',
      unitOrVariant: 'Men · UK 9 · White/Black',
      iconName: 'shoe',
      accentColor: Color(0xFF0F172A),
      rating: 4.5,
      reviewCount: 7420,
      keywords: ['nike', 'shoes', 'sneakers', 'air max', 'footwear', 'running'],
      quickEligible: false,
      priceHistory30d: [
        7995, 7595, 7295, 6995, 6795, 6495, 6695, 6395, 6195, 5995, 6295, 5895,
        5995, 5795, 5695, 5595,
      ],
      offers: [
        _SeedOffer(
          platformId: 'myntra',
          price: 5595,
          mrp: 7995,
          bankOffer: 'Extra ₹400 off w/ coupon NIKE400',
          offerNote: '14-day easy size exchange',
          rating: 4.6,
          reviewCount: 3820,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'ajio',
          price: 5799,
          mrp: 7995,
          bankOffer: '₹300 off on SBI cards',
          rating: 4.4,
          reviewCount: 1640,
          standardEtaDays: 4,
        ),
        _SeedOffer(
          platformId: 'flipkart',
          price: 5999,
          mrp: 7995,
          rating: 4.4,
          reviewCount: 1120,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'tata_cliq',
          price: 6199,
          mrp: 7995,
          offerNote: '100% authentic tag check',
          rating: 4.5,
          reviewCount: 490,
          standardEtaDays: 4,
        ),
        _SeedOffer(
          platformId: 'amazon',
          price: 6295,
          mrp: 7995,
          rating: 4.3,
          reviewCount: 350,
          standardEtaDays: 2,
        ),
      ],
    ),
    _SeedProduct(
      id: 'minimalist-vitc-30',
      title: 'Minimalist 10% Vitamin C Serum',
      brand: 'Minimalist',
      category: 'Beauty',
      unitOrVariant: '30 ml · Dropper Bottle',
      iconName: 'serum',
      accentColor: Color(0xFF0E7490),
      rating: 4.5,
      reviewCount: 41200,
      keywords: ['minimalist', 'vitamin c', 'serum', 'skincare', 'beauty', 'face'],
      priceHistory30d: [
        699, 699, 664, 649, 639, 629, 649, 619, 629, 609, 619, 599, 609, 595,
        599, 589,
      ],
      offers: [
        _SeedOffer(
          platformId: 'myntra',
          price: 589,
          mrp: 699,
          offerNote: 'Extra 10% on 2+ beauty items',
          rating: 4.6,
          reviewCount: 14200,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'amazon',
          price: 599,
          mrp: 699,
          rating: 4.5,
          reviewCount: 16800,
          standardEtaDays: 1,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 619,
          mrp: 699,
          offerNote: 'Direct brand batch',
          rating: 4.6,
          reviewCount: 4100,
        ),
        _SeedOffer(
          platformId: 'zepto',
          price: 612,
          mrp: 699,
          offerNote: '10-min skincare drop',
          rating: 4.5,
          reviewCount: 3400,
        ),
        _SeedOffer(
          platformId: 'instamart',
          price: 625,
          mrp: 699,
          rating: 4.4,
          reviewCount: 1700,
        ),
        _SeedOffer(
          platformId: 'tata_cliq',
          price: 629,
          mrp: 699,
          rating: 4.4,
          reviewCount: 1000,
          standardEtaDays: 3,
        ),
      ],
    ),
    _SeedProduct(
      id: 'dyson-v8-absolute',
      title: 'Dyson V8 Absolute Cordless Vacuum',
      brand: 'Dyson',
      category: 'Home',
      unitOrVariant: 'Cordless · 2-Yr Warranty',
      iconName: 'vacuum',
      accentColor: Color(0xFF475569),
      rating: 4.6,
      reviewCount: 4120,
      keywords: ['dyson', 'v8', 'vacuum', 'cleaner', 'cordless', 'home'],
      quickEligible: false,
      priceHistory30d: [
        34900, 34900, 32900, 31900, 31490, 30900, 31900, 29900, 29490, 28900,
        29490, 28490, 28900, 27900, 28490, 27900,
      ],
      offers: [
        _SeedOffer(
          platformId: 'amazon',
          price: 27900,
          mrp: 43900,
          bankOffer: '₹2,500 off on ICICI cards',
          offerNote: 'No-cost EMI 12 months',
          rating: 4.6,
          reviewCount: 1980,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'croma',
          price: 28490,
          mrp: 43900,
          offerNote: 'Free in-home demo',
          rating: 4.6,
          reviewCount: 840,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'flipkart',
          price: 28990,
          mrp: 43900,
          rating: 4.5,
          reviewCount: 920,
          standardEtaDays: 3,
        ),
        _SeedOffer(
          platformId: 'reliance_digital',
          price: 29490,
          mrp: 43900,
          rating: 4.5,
          reviewCount: 380,
          standardEtaDays: 3,
        ),
      ],
    ),
    _SeedProduct(
      id: 'logitech-mx-master-3s',
      title: 'Logitech MX Master 3S Mouse',
      brand: 'Logitech',
      category: 'Electronics',
      unitOrVariant: '8K DPI · Graphite',
      iconName: 'mouse',
      accentColor: Color(0xFF334155),
      rating: 4.8,
      reviewCount: 11840,
      keywords: ['logitech', 'mx master', 'mouse', 'wireless', '3s', 'office'],
      priceHistory30d: [
        9995, 9495, 9295, 8995, 8895, 8795, 8995, 8595, 8495, 8695, 8395, 8295,
        8195, 8295, 8095, 7995,
      ],
      offers: [
        _SeedOffer(
          platformId: 'amazon',
          price: 7995,
          mrp: 10995,
          bankOffer: '5% back on Amazon Pay ICICI',
          rating: 4.8,
          reviewCount: 7420,
          standardEtaDays: 1,
        ),
        _SeedOffer(
          platformId: 'flipkart',
          price: 8295,
          mrp: 10995,
          rating: 4.7,
          reviewCount: 2810,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'croma',
          price: 8495,
          mrp: 10995,
          rating: 4.7,
          reviewCount: 940,
          standardEtaDays: 2,
        ),
        _SeedOffer(
          platformId: 'blinkit',
          price: 8995,
          mrp: 10995,
          offerNote: 'Instant desk upgrade',
          rating: 4.6,
          reviewCount: 280,
        ),
        _SeedOffer(
          platformId: 'zepto',
          price: 8895,
          mrp: 10995,
          offerNote: 'Available at tech hub',
          rating: 4.6,
          reviewCount: 390,
        ),
      ],
    ),
  ];

  static List<ProductDeal> buildCatalogForPin(PinCodeInfo pinInfo) {
    return _seeds.map((seed) => _materialize(seed, pinInfo)).toList();
  }

  static ProductDeal? findById(String id, PinCodeInfo pinInfo) {
    for (final seed in _seeds) {
      if (seed.id == id) return _materialize(seed, pinInfo);
    }
    return null;
  }

  static List<ProductDeal> search(String query, PinCodeInfo pinInfo) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return buildCatalogForPin(pinInfo);

    final tokens = normalized
        .split(RegExp(r'\s+'))
        .where((t) => t.length >= 2)
        .toList();

    final scored = <(int, _SeedProduct)>[];
    for (final seed in _seeds) {
      var score = 0;
      final titleL = seed.title.toLowerCase();
      final brandL = seed.brand.toLowerCase();
      final catL = seed.category.toLowerCase();
      if (titleL.contains(normalized)) score += 10;
      if (brandL.contains(normalized)) score += 6;
      if (catL.contains(normalized)) score += 4;
      for (final kw in seed.keywords) {
        if (kw.contains(normalized) || normalized.contains(kw)) score += 5;
      }
      for (final t in tokens) {
        if (titleL.contains(t)) score += 3;
        if (brandL.contains(t)) score += 2;
        if (seed.keywords.any((k) => k.contains(t))) score += 2;
      }
      if (score > 0) {
        scored.add((score, seed));
      }
    }

    scored.sort((a, b) => b.$1.compareTo(a.$1));
    return scored.map((e) => _materialize(e.$2, pinInfo)).toList();
  }

  static ProductDeal _materialize(_SeedProduct seed, PinCodeInfo pinInfo) {
    final offers = <PlatformOffer>[];
    final pinOffset = (pinInfo.pinCode.codeUnitAt(5) - 48) % 3; // slight hyperlocal shift

    for (final raw in seed.offers) {
      final platform = StorePlatforms.byId(raw.platformId);
      if (platform == null) continue;

      if (platform.isQuick) {
        final svc = IndianPinCodes.evaluateQuickServiceability(
          platform: platform,
          pinInfo: pinInfo,
          orderValue: raw.price,
        );
        // Hyperlocal grocery/electronics variance (-₹1 to +₹2 on small items, tiny % on big items)
        final adjustedPrice = raw.price < 500
            ? (raw.price + (pinOffset - 1)).clamp(1.0, raw.mrp)
            : raw.price;
        offers.add(
          PlatformOffer(
            platform: platform,
            price: adjustedPrice,
            mrp: raw.mrp,
            deliveryFee: svc.deliveryFee.toDouble(),
            handlingFee: svc.handlingFee.toDouble(),
            etaLabel: svc.isServiceable ? svc.etaLabel : 'Unavailable',
            etaMinutes: svc.etaMinutes,
            url: platform.buildSearchUrl(seed.title, pinCode: pinInfo.pinCode),
            inStock: true,
            isServiceableAtPin: svc.isServiceable,
            rating: raw.rating,
            reviewCount: raw.reviewCount,
            bankOffer: raw.bankOffer,
            offerNote: svc.surgeNote ?? raw.offerNote,
            unavailabilityReason: svc.reason,
            distanceKm: svc.isServiceable ? svc.distanceKm : null,
          ),
        );
      } else {
        final extraDay = pinInfo.zoneTier == ZoneTier.tier3
            ? 2
            : (pinInfo.zoneTier == ZoneTier.tier2 ? 1 : 0);
        final etaDays = raw.standardEtaDays + extraDay;
        final freeShip = platform.freeDeliveryThreshold == 0 ||
            raw.price >= platform.freeDeliveryThreshold;
        final fee = freeShip ? 0.0 : platform.baseDeliveryFee.toDouble();
        offers.add(
          PlatformOffer(
            platform: platform,
            price: raw.price,
            mrp: raw.mrp,
            deliveryFee: fee,
            handlingFee: 0,
            etaLabel: etaDays == 1 ? 'Tomorrow' : '$etaDays days',
            etaMinutes: etaDays * 24 * 60,
            url: platform.buildSearchUrl(seed.title, pinCode: pinInfo.pinCode),
            inStock: true,
            isServiceableAtPin: true,
            rating: raw.rating,
            reviewCount: raw.reviewCount,
            bankOffer: raw.bankOffer,
            offerNote: raw.offerNote,
          ),
        );
      }
    }

    return ProductDeal(
      id: seed.id,
      title: seed.title,
      brand: seed.brand,
      category: seed.category,
      unitOrVariant: seed.unitOrVariant,
      iconName: seed.iconName,
      accentColor: seed.accentColor,
      rating: seed.rating,
      reviewCount: seed.reviewCount,
      priceHistory30d: seed.priceHistory30d,
      offers: offers,
      dataSource: DataSourceKind.smartCatalog,
      pinCode: pinInfo.pinCode,
      quickEligible: seed.quickEligible,
    );
  }
}
