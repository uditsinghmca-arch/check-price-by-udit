import 'dart:convert';

import 'package:deal_pulse/data/platforms_and_pincodes.dart';
import 'package:deal_pulse/main.dart';
import 'package:deal_pulse/services/price_service.dart';
import 'package:deal_pulse/services/storage_service.dart';
import 'package:deal_pulse/state/app_state.dart';
import 'package:deal_pulse/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Domain helpers', () {
    test('formatInr formats Indian numbering correctly', () {
      expect(formatInr(68), '₹68');
      expect(formatInr(999), '₹999');
      expect(formatInr(18999), '₹18,999');
      expect(formatInr(124990), '₹1,24,990');
      expect(formatInr(0, showZeroAsFree: true), 'FREE');
    });

    test('Indian PIN validation and quick-commerce serviceability', () {
      expect(IndianPinCodes.isValidPinCode('400001'), isTrue);
      expect(IndianPinCodes.isValidPinCode('560034'), isTrue);
      expect(IndianPinCodes.isValidPinCode('012345'), isFalse);
      expect(IndianPinCodes.isValidPinCode('40001'), isFalse);

      final metro = IndianPinCodes.exactMatch('560034')!;
      final metroMatrix = IndianPinCodes.quickMatrixForPin(metro);
      expect(metroMatrix.every((m) => m.isServiceable), isTrue);

      final tier3 = IndianPinCodes.exactMatch('175131')!;
      final tier3Matrix = IndianPinCodes.quickMatrixForPin(tier3);
      final metroCount = metroMatrix.where((m) => m.isServiceable).length;
      final tier3Count = tier3Matrix.where((m) => m.isServiceable).length;
      expect(tier3Count, lessThan(metroCount));
    });

    test('PriceService parses shopping URLs cleanly', () {
      final service = PriceService();
      final amazon = service.parseInput(
        'https://www.amazon.in/Apple-iPhone-16-128-GB/dp/B0DGJHBX5Y',
      );
      expect(amazon.$3, isTrue);
      expect(amazon.$2, 'amazon.in');
      expect(amazon.$1, 'Apple iPhone 16 128 GB');

      final blinkit = service.parseInput(
        'https://blinkit.com/prn/amul-taaza-toned-milk/prid/12872',
      );
      expect(blinkit.$3, isTrue);
      expect(blinkit.$2, 'blinkit.com');
      expect(blinkit.$1, 'amul taaza toned milk');

      // Mohali / Chandigarh 160xxx coordinates resolve cleanly
      final mohali = IndianPinCodes.offlineLookup('160059');
      final coords = IndianPinCodes.coordsForPin(mohali);
      expect(coords.$1, closeTo(30.7, 0.2));
      expect(coords.$2, closeTo(76.7, 0.2));
    });

    test('QuickCommerceAPI returns live prices, stock count, and out-of-stock state', () async {
      final mockClient = MockClient((req) async {
        final platform = req.url.queryParameters['platform'];
        if (platform == 'Amazon') {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'credits_remaining': 95,
              'data': {
                'products': [
                  {
                    'name': 'OnePlus Nord 6 5G',
                    'brand': 'OnePlus',
                    'mrp': 34999,
                    'offer_price': 29999,
                    'available': true,
                    'inventory': 4,
                    'rating': 4.5,
                    'deeplink': 'https://www.amazon.in/dp/TEST',
                  },
                ],
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'status': 'success',
            'data': {
              'products': [
                {
                  'name': 'OnePlus Nord 6 5G',
                  'mrp': 34999,
                  'offer_price': 31999,
                  'available': false,
                },
              ],
            },
          }),
          200,
        );
      });
      final service = PriceService(client: mockClient);
      final outcome = await service.search(
        rawInput: 'Nord 6',
        pinInfo: IndianPinCodes.offlineLookup('160059'),
        serpApiKey: '',
        quickCommerceApiKey: 'test-key',
      );
      expect(outcome.isLive, isTrue);
      final deal = outcome.products.first;
      final amazonOffer = deal.offers.firstWhere((o) => o.platform.id == 'amazon');
      expect(amazonOffer.price, 29999);
      expect(amazonOffer.inStock, isTrue);
      expect(amazonOffer.availabilityBadgeText, 'In Stock · Only 4 left');
      final otherOffer = deal.offers.firstWhere((o) => o.platform.id != 'amazon');
      expect(otherOffer.inStock, isFalse);
      expect(otherOffer.availabilityBadgeText, 'Out of Stock');
    });

    test('sanitizeApiKey cleans prefixes and testQuickCommerceKey uses free /v1/credits', () async {
      final raw = '  X-API-Key: "qc_test_123\n"  ';
      final service = PriceService(
        client: MockClient((req) async {
          expect(req.url.path, '/v1/credits');
          if (req.headers['X-API-Key'] == 'qc_test_123') {
            return http.Response(
              jsonEncode({'summary': {'total_available': 98}}),
              200,
            );
          }
          return http.Response(
            jsonEncode({'detail': 'Invalid API key'}),
            401,
          );
        }),
      );
      expect(service.sanitizeApiKey(raw), 'qc_test_123');
      final okRes = await service.testQuickCommerceKey(
        raw,
        IndianPinCodes.offlineLookup('160059'),
      );
      expect(okRes.$1, isTrue);
      expect(okRes.$2, contains('98 credits'));

      final badRes = await service.testQuickCommerceKey(
        'wrong_key',
        IndianPinCodes.offlineLookup('160059'),
      );
      expect(badRes.$1, isFalse);
      expect(badRes.$2, contains('HTTP 401'));
      expect(badRes.$2, contains('Invalid API key'));
    });
  });

  group('Check Price by Udit widget flow', () {
    testWidgets('renders home, PIN code, navigation tabs, and detail view',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final appState = AppState(storage: storage)..hydrate();

      await tester.pumpWidget(CheckPriceApp(appState: appState));
      await tester.pumpAndSettle();

      // Brand header and active PIN code are visible
      expect(find.text('Check Price by Udit'), findsOneWidget);
      expect(find.textContaining('400001'), findsWidgets);

      // Navigate into Compare tab
      await tester.tap(find.text('Compare'));
      await tester.pumpAndSettle();
      expect(find.text('Compare Any Product'), findsOneWidget);

      // Navigate into Alerts tab
      await tester.tap(find.text('Alerts'));
      await tester.pumpAndSettle();
      expect(find.text('Alerts & Saved'), findsOneWidget);

      // Navigate into Settings tab
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings & Delivery Hub'), findsOneWidget);
      expect(find.text('Quick-Delivery Serviceability Matrix'), findsOneWidget);

      // Back to Discover and open iPhone 16 detail comparison screen
      await tester.tap(find.text('Discover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apple iPhone 16 (128 GB)').first);
      await tester.pumpAndSettle();
      expect(find.text('Price Comparison'), findsOneWidget);
      expect(find.text('CHEAPEST DEAL'), findsOneWidget);
      expect(find.text('FASTEST AT PIN'), findsOneWidget);
    });
  });
}
