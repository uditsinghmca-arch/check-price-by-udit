import 'package:deal_pulse/data/platforms_and_pincodes.dart';
import 'package:deal_pulse/main.dart';
import 'package:deal_pulse/services/price_service.dart';
import 'package:deal_pulse/services/storage_service.dart';
import 'package:deal_pulse/state/app_state.dart';
import 'package:deal_pulse/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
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
